# ImageUploadUtility - (c) 2012-2014 Juxtaposition. All Rights Reserved.
# This program is distributed under the terms of the
# GNU General Public License, version 2.
#

package ImageUploadUtility::Plugin;
use strict;
use warnings;
use Carp;
use Data::Dumper;
use MT::Util qw( perl_sha1_digest_hex );

use constant DO_NOT_CONVERT     => 0;
use constant CONVERT_MULTI_BYTE => 1;
use constant FORCE_CONVERT      => 2;
use constant RESIZE_DISABLED    => 0;
use constant RESIZE_LONGSIDE    => 1;
use constant RESIZE_WIDTH       => 2;

use constant DEBUG => 0;

sub init_app {
    my ($cb, $app) = @_;

    my $plugin = $app->component('ImageUploadUtility')
        or croak "Plugin not found.";
    my $has_community = eval { require MT::App::Community; 1 } ? 1 : 0;

    # Resize uploaded image
    require MT::CMS::Asset;
    no strict 'refs';
    no warnings 'redefine';
    my $saved_upload_file = \&MT::CMS::Asset::upload_file;
    my $saved_handle_upload = $has_community ? \&MT::App::Community::_handle_upload : undef;
    my $_upload_file = sub {
        my $app = shift;
        my $blog_id = $app->param('blog_id') || 0;
        my $edit_field = $app->param('edit_field') || '';
        my $enable_resize = $plugin->enable_resize($blog_id);
        my $watermark_asset_id = $plugin->watermark_asset_id($blog_id);
        my $insert_watermark = $watermark_asset_id ? 1 : 0;

        unless($app->param('entry_insert')
                   || $edit_field =~ m!^customfield_!
                       || ref $app eq 'MT::App::Community') {
            $enable_resize = 0;
            $insert_watermark = 0;
        }
        my $strip_exif = $plugin->strip_exif($blog_id);

        # jpeg compression level
        my $jpeg_quality = $plugin->jpeg_quality($blog_id);

        unless($enable_resize || $strip_exif || $jpeg_quality || $insert_watermark) {
            if (ref $app eq 'MT::App::CMS') {
                return &$saved_upload_file($app, @_);
            } elsif ($has_community && ref $app eq 'MT::App::Community') {
                return &$saved_handle_upload($app, @_);
            } else {
                croak 'Unknown app.';
            }
        }

        require MT::Image;
        no strict 'refs';
        no warnings 'redefine';
        my $saved_check_upload = \&MT::Image::check_upload;
        local *MT::Image::check_upload = sub {
            my $class = shift;
            my %params = @_;
            my ($w, $h, $id, $write_file) = &$saved_check_upload($class, @_);

            # saved_check_uploadはpdfをhandlingできないので、w/h/idをここで書き換える
            if($plugin->has_extra && $plugin->enable_pdf_thumbnail) {
                require File::Basename;
                my $localfile = $params{Local} || '';
                my ( $filename, $path, $ext )
                    = ( File::Basename::fileparse( $localfile, qr/[A-Za-z0-9]+$/ ) );
                if($id ne 'pdf' && $ext eq 'pdf' 
                    && !defined $w && !defined $h && $write_file) {
                    ($w, $h) = ImageUploadUtility::Plugin::Extra::get_size(Fh => $params{Fh});
                    if($w && $h) {
                        return ($w, $h, 'pdf', $write_file);
                    }
                }
            }

            unless($w && $h && $write_file
                       && $id =~ m!^(?:jpg|gif|png)$!i
                           && ($enable_resize || $strip_exif 
                               || $jpeg_quality || $insert_watermark)) {
                return ($w, $h, $id, $write_file);
            }

            my $fh = $params{Fh};
            seek $fh, 0, 0;
            my $uploaded_data = eval { local $/; <$fh> };
            seek $fh, 0, 0;
            my $img = $class->new( Data => $uploaded_data, Type => lc($id) )
                or return $class->error($class->errstr);
            my $magick = $img->{magick};
            if($magick) {
                if ( $strip_exif ) {
                    $magick->Strip() if $magick->can('Strip');
                    _log('strip exif: 1');
                }
                if ( $magick && $id =~ m!^jpg$!i && $jpeg_quality ) {
                    $magick->Set(quality => $jpeg_quality);
                    _log('change jpeg quality: 1');
                }
            }

            # resize image
            my ($resized_data, $max_size, $long_side);
            if ($enable_resize == RESIZE_LONGSIDE) {
                $max_size = $plugin->max_size($blog_id);
                $long_side = $w >= $h ? 'Width' : 'Height';
            }
            elsif ($enable_resize == RESIZE_WIDTH) {
                $max_size = $plugin->max_width($blog_id);
                $long_side = 'Width';
            }
            if ($enable_resize && $max_size
                    && (($long_side eq 'Width' && defined($w) && $w > $max_size)
                            || ($long_side eq 'Height' && defined($h) && $h > $max_size))) {
                # NOTE: scale method will remove exif info.
                ( $resized_data, $w, $h ) = $img->scale( $long_side => $max_size )
                    or return $class->error( $img->errstr );
                _log('resize image: 1');
            }
    
            # add watermark
            if ($plugin->has_extra && $magick && $insert_watermark) {
                if (ImageUploadUtility::Plugin::Extra::add_watermark($app, $magick, $watermark_asset_id)) {
                    $resized_data = undef;
                    _log('insert watermark: 1');
                }
            }

            if ( !$resized_data ) {
                if ( !$magick ) {
                    return ( $w, $h, $id, $write_file );
                }
                else {
                    $resized_data = $magick->ImageToBlob;
                }
            }

            my $file_size = length $resized_data;
            my $max_filesize = $params{Max};
            if ($max_filesize && $max_filesize < $file_size) {
                return $class->error(
                    MT->translate(
                        "File size exceeds maximum allowed: [_1] > [_2]",
                        $file_size, $max_filesize,
                    )
                );
            }

            return (
                $w, $h, $id,
                sub {
                    $params{Fmgr}->put_data($resized_data, $params{Local}, 'upload');
                },
            );
        };

        if (ref $app eq 'MT::App::CMS') {
            return &$saved_upload_file($app, @_);
        } elsif ($has_community && ref $app eq 'MT::App::Community') {
            return &$saved_handle_upload($app, @_);
        } else {
            croak 'Unknown app.';
        }
    };
    *MT::CMS::Asset::upload_file = $_upload_file;
    *MT::App::Community::_handle_upload = $_upload_file if $has_community;

    # Convert multibyte filename
    require MT::App;
    my $saved_upload_info = \&MT::App::upload_info;
    *MT::App::upload_info = sub {
        my $app = shift;
        my ($param_name) = @_;
        $param_name ||= 'file'; # default parameter name for uploaded file.
        my $blog_id = $app->param('blog_id') || 0;
        my ($fh, $info) = &$saved_upload_info($app, @_);
        my $enable_rename = $plugin->enable_rename($blog_id);
        my $ext_lowercase = $plugin->ext_lowercase($blog_id);
        return ($fh, $info) unless $enable_rename || $ext_lowercase;
        return unless $fh;

        my $scalar_fh = $$fh;
        my ($fno, $name) = $scalar_fh =~ m/^\*(\w+::fh\d{5})(.+)$/;
        if($fno && $name) {
            $name =~ s!\\!/!g;
            $name =~ s!^.*/!!;
            my ($filename, $dirname, $ext)
                = (File::Basename::fileparse($name, qr/[A-Za-z0-9]+$/));
            return ($fh, $info) unless $filename;

            if(($enable_rename == CONVERT_MULTI_BYTE && $filename =~ m/[^\x20-\x7E]/)
                || $enable_rename == FORCE_CONVERT) {
                my $format = $plugin->rename_format($blog_id);
                require MT::Template;
                my $tmpl = MT::Template->new(
                    type   => 'scalarref',
                    source => \$format,
                );
                my $random_number = perl_sha1_digest_hex($app->make_magic_token);
                my $path = $tmpl->output({
                    random_number => $random_number,
                });
                $path = time() unless $path;
                $ext = lc $ext if $ext_lowercase && $ext;
                $path .= '.' . $ext if $ext;

                $app->param('fname', $path);
                $app->param($param_name, $path);
            }
            elsif ($ext_lowercase && $ext) {
                my $path = $filename . lc $ext; 
                $app->param('fname', $path);
                $app->param($param_name, $path);
            }
        }
        return ($fh, $info);
    };

    if($plugin->has_extra) {
        ImageUploadUtility::Plugin::Extra::init_app($cb, $app);
    }

    return 1;
}

use POSIX qw(floor);

sub _adjust_size {
    my ($w, $h, $fw, $fh, $max) = @_;
    my $dir = $w >= $h ? 'w' : 'h';
    my $ratio;
    if($dir eq 'w' && $w > $max) {
        $w = $max;
        $ratio = $w / $fw;
        $h = floor($fh * $ratio);
    }
    elsif($dir eq 'h' && $h > $max) {
        $h = $max;
        $ratio = $h / $fh;
        $w = floor($fw * $ratio);
    }
    return ($w, $h);
}

sub _log {
    MT->component('ImageUploadUtility')->doLog(@_) if DEBUG;
}

sub fltr_image_max_size {
    my ($str, $val, $ctx) = @_;
    my $max_size = $val;
    return $str unless $max_size;

    $str =~ s!
                 ( # $1 = whole tag
                     <(?:[Ii][Mm][Gg])
                     ([^>]+) # $2 = pre attr
                     src="([^"]+)" # $3 = src
                     ([^>]*) # $4 = post attr
                     \/?>
                 )
             !
                 resize_image($ctx, $max_size, $1, $3, "$2 $4")
             !gxmse;

    return $str;
}

sub fltr_image_max_width {
    my ($str, $val, $ctx) = @_;
    my $max_width = $val;
    return $str unless $max_width;

    $str =~ s!
                 ( # $1 = whole tag
                     <(?:[Ii][Mm][Gg])
                     ([^>]+) # $2 = pre attr
                     src="([^"]+)" # $3 = src
                     ([^>]*) # $4 = post attr
                     \/?>
                 )
             !
                 resize_image($ctx, $max_width, $1, $3, "$2 $4", 'width')
             !gxmse;

    return $str;
}

sub resize_image {
    my ($ctx, $max_size, $tag, $src, $attr, $long_side) = @_;
    return $tag unless $tag && $src && $attr;
    return $tag unless $max_size;
    return $tag unless $attr =~ m!class="mt-image-(none|left|right|center)"!;
    my $align = $1;

    require URI;
    my $uri = URI->new($src);
    my @paths = $uri->path_segments;
    my $file = pop @paths
        or return $tag;
    my ($base, $path, $ext) =
        File::Basename::fileparse($file, qr/[A-Za-z0-9]+$/);
    return $tag unless $ext =~ m!(?:jpe?g|gif|png)!i;
    my $filename = $base.$ext;

    require MT::Asset;
    my $asset;
    my @assets = MT::Asset->load(
        {
            file_name => $filename,
            class => 'image',
        },
    ) or return $tag;
    foreach my $a (@assets) {
        if($src eq $a->url) {
            $asset = $a;
            last;
        }
    }
    return $tag unless $asset;

    if(_need_resize($asset, $max_size, $long_side)) {
        if($asset->parent) {
            my $parent = MT::Asset->load($asset->parent)
                or return $tag;
            return $tag unless _need_resize($parent, $max_size, $long_side);
            $asset = $parent;
        }
        my ($max_w, $max_h) = _max_dimension($asset, $max_size, $long_side);
        my $param = {
            id => $asset->id,
            new_entry => 1,
            thumb => 1,
            thumb_width => $max_w,
            thumb_height => $max_h,
            align => $align,
            include => 1,
            wrap_text => 1,
        };
        my $html = create_thumbnail_link($asset, $param)
            or return $tag;
        $html =~ s!(?:<a[^>]+>)?(<img[^>]+\/>)(?:<\/a>)?!$1!;
        return $html;
    }

    return $tag;
}

sub create_thumbnail_link {
    my ($asset, $param) = @_;

    my $app = MT->instance;
    my $plugin = $app->component('ImageUploadUtility')
        or croak 'Plugin not found.'; 
    if($plugin->has_extra) {
        my $ext = $asset->file_ext || '';
        if($ext eq 'pdf') {
            return ImageUploadUtility::Plugin::Extra::create_thumbnail_link($asset, $param);
        }
    }

    $asset->on_upload($param)
        or return;
    my $html = $asset->as_html($param)
        or return;

    return $html;
}

sub _need_resize {
    my ($asset, $max_size, $long_side) = @_;
    my ($w, $h) = _asset_dimension($asset);
    unless(defined $long_side && $long_side =~ m!^(?:width|height)$!) {
        $long_side = $w >= $h ? 'width' : 'height';
    }
    if ($max_size
            && (($long_side eq 'width' && defined($w) && $w > $max_size)
                    || ($long_side eq 'height' && defined($h) && $h > $max_size))) {
        return 1;
    }
    return;
}

sub _max_dimension {
    my ($asset, $max_size, $long_side) = @_;
    my ($w, $h) = _asset_dimension($asset);
    unless(defined $long_side && $long_side =~ m!^(?:width|height)$!) {
        $long_side = $w >= $h ? 'width' : 'height';
    }
    my ($max_w, $max_h) = $long_side eq 'width'
        ? ($max_size, undef) : (undef, $max_size);
    return ($max_w, $max_h);
}

sub _asset_dimension {
    my ($asset) = @_;
    my $app = MT->instance;
    my $plugin = $app->component('ImageUploadUtility')
        or croak 'Plugin not found.'; 
    if($plugin->has_extra) {
        my $ext = $asset->file_ext || '';
        if($ext eq 'pdf') {
            return ImageUploadUtility::Plugin::Extra::_asset_dimension($asset);
        }
    }
    my $meta = $asset->metadata;
    return ($meta->{image_width}, $meta->{image_height});
}

1;
__END__
