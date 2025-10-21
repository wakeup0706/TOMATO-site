# ImageUploadUtility - (c) 2012-2014 Juxtaposition. All Rights Reserved.
# This program is distributed under the terms of the
# GNU General Public License, version 2.
#

package MT::Plugin::ImageUploadUtility;

use strict;
use warnings;
use Carp;
use MT::Plugin;
use base qw( MT::Plugin );

our $PLUGIN_NAME = 'ImageUploadUtility';
our $VERSION = '1.31';

use MT;
my $plugin = MT::Plugin::ImageUploadUtility->new({
    id => 'ImageUploadUtility',
    key => __PACKAGE__,
    name => "<__trans phrase='$PLUGIN_NAME'>",
    version => $VERSION,
    description => "<__trans phrase='This plugin allows you to resize uplodaed image and to convert multibyte file name.'>",
    author_name => 'Juxtaposition',
    author_link => 'http://www.lat43n.com/',
    plugin_link => 'http://skeleton.juxtaposition.jp/image-upload-utility/',
    doc_link => 'http://skeleton.juxtaposition.jp/image-upload-utility/',
    l10n_class => 'ImageUploadUtility::L10N',
    blog_config_template => 'blog_config.tmpl',
    system_config_template => \&system_config_template,
    settings => new MT::PluginSettings([
        ['image_upload_utility_enable_resize',           { Default => 1 }],
        ['image_upload_utility_max_size',                { Default => 960 }],
        ['image_upload_utility_enable_rename',           { Default => 1 }],
        ['image_upload_utility_rename_format',           { Default => '<mt:date format="%Y%m%d%H%M%S" />-<mt:var name="random_number" />' }],
        ['image_upload_utility_strip_exif',              { Default => 1 }],
        ['image_upload_utility_watermark_asset_id',      { Default => 0 }],
        ['image_upload_utility_watermark_position',      { Default => 'SouthEast' }],
        ['image_upload_utility_watermark_opacity',       { Default => 100 }],
        ['image_upload_utility_watermark_always_use',    { Default => 1 }],
        ['image_upload_utility_max_width',               { Default => 960 }],
        ['image_upload_utility_ext_lowercase',           { Default => 1 }],
        ['image_upload_utility_jpeg_quality',            { Default => '80' }],
        ['image_upload_utility_enable_pdf_thumbnail',    { Default => 0, Scope => 'system' }],
    ]),
});

MT->add_plugin($plugin);

sub instance { $plugin; }

use constant ENABLE_EXTRA => 0;

BEGIN {
    my $has_plugin_extra = eval { require ImageUploadUtility::Plugin::Extra; 1 } ? 1 : 0;
    sub has_extra { 
        return ENABLE_EXTRA && is_mt52_or_later() && $has_plugin_extra; 
    }
}

sub init_registry {
    my $plugin = shift;
    $plugin->SUPER::init_registry;
    my $registry = {
        callbacks =>  {
            'init_app'
                => '$ImageUploadUtility::ImageUploadUtility::Plugin::init_app',
        },
        tags => {
            modifier => {
                'image_max_size' => sub {
                    require ImageUploadUtility::Plugin;
                    ImageUploadUtility::Plugin::fltr_image_max_size(@_);
                },
                'image_max_width' => sub {
                    require ImageUploadUtility::Plugin;
                    ImageUploadUtility::Plugin::fltr_image_max_width(@_);
                },
            },
        },
    };
            
    if($plugin->has_extra) {
        $registry = ImageUploadUtility::Plugin::Extra::merge_registry($plugin, $registry);
    }

    $plugin->registry($registry);

    return 1;
}

sub is_mt52_or_later {
    return (substr(MT->version_number, 0, 3) eq '5.2')
        || (substr(MT->version_number, 0, 1) >= 6);
}

sub doLog {
    my ($plugin, $msg) = @_;
    $msg = $plugin unless ref $plugin;
    return unless defined($msg);

    require MT::Log;
    my $log = MT::Log->new;
    $log->message($msg) ;
    $log->save or die $log->errstr;
    return;
}

sub system_config_template {
    my $plugin = shift;
    if($plugin->has_extra) {
        return $plugin->load_tmpl('system_config.tmpl');
    }
    return;
}

sub load_config {
    my $plugin = shift;
    my ($param, $scope) = @_;
    $plugin->SUPER::load_config($param, $scope);
    if ($scope =~ m/blog:(\d+)/)  {
        my $blog_id = $1;
        $param->{blog_id} = $blog_id;
    }
    if ($plugin->has_extra) {
        $param->{image_upload_utility_has_extra} = 1;
    }
}

sub save_config {
    my $plugin = shift;
    my ($param, $scope) = @_;
    my $vars_scope = $scope;
    $vars_scope =~ s/:.*//;
    $vars_scope = 'system' unless $vars_scope;
    if($vars_scope ne 'system') {
        my $pattern = '^image_upload_utility_(max_size|thumbnail_max_size|rename_format|max_width|jpeg_quality|watermark_opacity)$';
        foreach my $key (keys %$param) {
            next unless $key =~ m!$pattern!;
            my $name = $1;
            my $value = $param->{$key};
            if($name =~ m!^(?:max_size|thumbnail_max_size|max_width)$!
                && !($value =~ m!^\d+$! && $value > 0)) {
                return $plugin->error(
                    $plugin->translate(
                        '([_1]) must be greater than 0.',
                        $plugin->translate($name),
                    )
                );
            }
            elsif($name =~ m!^(?:jpeg_quality|watermark_opacity)$!
                && !(defined $value && (length $value == 0 || ($value =~ m!^\d+$! && $value >= 0 && $value <= 100 )))) {
                return $plugin->error(
                    $plugin->translate(
                        '([_1]) must be empty string or integer(0-100).',
                        $plugin->translate($name),
                    ),
                );
            }
            elsif($name =~ m!^rename_format!
                && !(defined $value && length $value > 0)) {
                return $plugin->error(
                    $plugin->translate(
                        '([_1]) must be specified.',
                        $plugin->translate($name),
                    )
                );
            }
        }
    }

    my $app = MT->instance;
    if($app && $app->can('reboot')) {
        $app->reboot;
    }

    if($vars_scope eq 'system') {
        if($plugin->has_extra) {
            my $value = exists $param->{image_upload_utility_enable_pdf_thumbnail} ? $param->{image_upload_utility_enable_pdf_thumbnail} : 0;
            my $old_value = $plugin->SUPER::get_config_value('image_upload_utility_enable_pdf_thumbnail', $scope) || 0;
            if($value != $old_value) {
                ImageUploadUtility::Plugin::Extra::toggle_asset_type($plugin, $value);
            }
        }
    }

    return $plugin->SUPER::save_config(@_);
}

sub get_config_value {
    my $plugin = shift;
    my ($key, $blog_id) = @_;
    my $scope = 'system';
    if($blog_id) {
        $scope = 'blog:'.$blog_id;
    }
    return $plugin->SUPER::get_config_value(
        'image_upload_utility_'.$key, $scope
    );
}

sub jpeg_quality {
    my $plugin = shift;
    my ($blog_id) = @_;
    my $jpeg_quality = $plugin->get_config_value('jpeg_quality', $blog_id);
    if (defined $jpeg_quality && $jpeg_quality eq '') {
        $jpeg_quality = MT->instance->config->IUUJpegQuality;
    }
    if(defined $jpeg_quality && $jpeg_quality =~ m!^\d+$!) {
        if($jpeg_quality < 0 || $jpeg_quality > 100) {
            $jpeg_quality = undef;
        }
    }
    else {
        $jpeg_quality = undef;
    }
    return $jpeg_quality;
}

sub DESTROY {}

sub AUTOLOAD {
    my $plugin = $_[0];
    (my $method = our $AUTOLOAD) =~ s!.+::!!;
    croak("Cannot find method '$method' for __PACKAGE__")
        unless ref $plugin;
    no strict 'refs';
    *$AUTOLOAD = sub {
        my $plugin = shift;
        return $plugin->get_config_value($method, @_);
    };
    goto &$AUTOLOAD;
}

1;
__END__
