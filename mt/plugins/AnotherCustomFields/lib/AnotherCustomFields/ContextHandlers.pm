package AnotherCustomFields::ContextHandlers;

use strict;
use MT;
use AnotherCustomFields::Util qw(
    load_field_info load_object init_field_options
);

sub install_tags {
    my ($cb, $app) = @_;

    # initialize
    my $plugin = MT->component('AnotherCustomFields');
    my $classes = $app->registry('acf_field_classes');
    my $html_reg = $app->registry('acf_field_types');

    # create asset type list
    require MT::Asset;
    my $asset_types = MT::Asset->class_labels;
    my %assets;
    foreach my $asset_type (keys %$asset_types) {
        $asset_type =~ s/(?:.*)\.(.*)/$1/;
        $assets{(lc $asset_type)} = 1;
    }

    # loop for each classes
    my $tags = {};
    my $plugins = {};
    for my $class (keys %$classes) {
        my $fields = load_field_info($class);
        for my $field (@$fields) {
            my $plg_id = $field->{field_plugin}->id;
            $plugins->{$plg_id} = $field->{field_plugin};
            my $tag = $field->{field_tag};
            next if (!$tag);
            $tag = lc $tag;
            my $a_tag = $tag;
            if ($tag =~ /^entry/) {
                $a_tag =~ s/^entry/page/;
            }
            elsif ($tag =~ /^category/) {
                $a_tag =~ s/^category/folder/;
            }
            elsif ($tag =~ /^blog/) {
                $a_tag =~ s/^blog/website/;
            }

            # install function tags
            $tags->{$plg_id}->{function}->{$tag} = sub {
                $field->{obj_class} = $class;
                local $_[0]->{__stash}{tag} = $tag;
                local $_[0]->{__stash}{field} = $field;
                return function_tag(@_);
            };
            # install asset tags
            if ($assets{$field->{field_type}}) {
                $tags->{$plg_id}->{block}->{$tag . 'asset'} = sub {
                    $field->{obj_class} = $class;
                    local $_[0]->{__stash}{tag} = $tag . 'asset';
                    local $_[0]->{__stash}{field} = $field;
                    return asset_block(@_);
                };
            }
            # install select / radio tags
            if ($field->{field_type} eq 'select' ||
                $field->{field_type} eq 'radio') {
                $tags->{$plg_id}->{block}->{$tag . 'options'} = sub {
                    $field->{obj_class} = $class;
                    local $_[0]->{__stash}{tag} = $tag . 'options';
                    local $_[0]->{__stash}{field} = $field;
                    return field_options(@_);
                };
            }

            # install child class tag
            if ($a_tag ne $tag) {
                $tags->{$plg_id}->{function}->{$a_tag} = sub {
                    $field->{obj_class} = $class;
                    local $_[0]->{__stash}{tag} = $a_tag;
                    local $_[0]->{__stash}{field} = $field;
                    return function_tag(@_);
                };
                if ($assets{$field->{field_type}}) {
                    $tags->{$plg_id}->{block}->{$a_tag . 'asset'} = sub {
                        $field->{obj_class} = $class;
                        local $_[0]->{__stash}{tag} = $a_tag . 'asset';
                        local $_[0]->{__stash}{field} = $field;
                        return asset_block(@_);
                    };
                }
                if ($field->{field_type} eq 'select' ||
                    $field->{field_type} eq 'radio') {
                    $tags->{$plg_id}->{block}->{$a_tag . 'options'} = sub {
                        $field->{obj_class} = $class;
                        local $_[0]->{__stash}{tag} = $a_tag . 'options';
                        local $_[0]->{__stash}{field} = $field;
                        return field_options(@_);
                    };
                }
            }

            # install plugin specific tags
            my $tag_installer = $html_reg->{$field->{field_type}}->{tag_installer};
            if ($tag_installer) {
                $tag_installer->($tags->{$plg_id}, $tag, $class, $field);
                if ($a_tag ne $tag) {
                    $tag_installer->($tags->{$plg_id}, $a_tag, $class, $field);
                }
            }
        }
    }

    # install tags
    for my $plg_id (keys %$tags) {
        my $plugin = $plugins->{$plg_id};
        my $reg = $plugin->registry;
        $reg->{tags} = $tags->{$plg_id};
        $plugin->registry($reg);
    }
    return 1;
}

sub function_tag {
    my ($ctx, $args) = @_;
    my $plugin = MT->component('AnotherCustomFields');

    # get field info
    my $field = $ctx->stash('field');
    my $tag = $ctx->stash('tag');
    return $ctx->error($plugin->translate('No field for tag [_1]', "MT${tag}"))
        if (!$field);
    my $field_name = $field->{field_name};
    my $class = $field->{obj_class};

    # read object
    my $obj = load_object($ctx, $class);
    return $ctx->error($plugin->translate('Not in [_1] context for tag [_2]', "MT${tag}", MT->translate($class)))
        if (!$obj);

    # out value
    my $value = $obj->column($field_name);
    my $type = $field->{field_data_type};
    if (!$value) {
        if ($type eq 'integer' ||
            $type eq 'float') {
            if ($field->{field_save_null}) {
                if (!defined($value)) {
                    $value = '';
                }
            }
            else {
                $value = 0;
            }
        }
        else {
            $value = '';
        }
    }
    if ($field->{field_type} eq 'datetime' ||
        $field->{field_type} eq 'date' ||
        $field->{field_type} eq 'time') {
        if ($value) {
            $args->{ts} = $value;
            return $ctx->build_date($args);
        }
        else {
            return '';
        }
    }
    elsif ($field->{field_type} eq 'select' ||
           $field->{field_type} eq 'radio') {
        init_field_options($field);
        my %options = map { $_->{option} => $_->{label} } @{$field->{field_options}};
        return $options{$value} ? $options{$value} : '';
    }
    else {
        return $value;
    }
}

sub asset_block {
    my ($ctx, $args) = @_;
    my $plugin = MT->component('AnotherCustomFields');

    # get field info
    my $field = $ctx->stash('field');
    my $tag = $ctx->stash('tag');
    return $ctx->error($plugin->translate('No field for tag [_1]', "MT${tag}"))
        if (!$field);

    my $field_name = $field->{field_name};
    my $class = $field->{obj_class};

    # read object
    my $obj = load_object($ctx, $class);
    return $ctx->error($plugin->translate('Not in [_1] context for tag [_2]', "MT${tag}"))
        if (!$obj);

    # load asset
    my $asset_id = $obj->column($field_name);
    return '' if (!$asset_id);
    require MT::Asset;
    my $asset = MT->model('asset')->load($asset_id);
    return '' if (!$asset);
    local $ctx->{__stash}{asset} = $asset;

    # build block
    my $tokens  = $ctx->stash('tokens');
    my $builder = $ctx->stash('builder');
    my $res     = '';
    defined(my $out = $builder->build($ctx, $tokens))
        or return $ctx->error($builder->errstr);
    $res .= $out;
    return $res;
}

sub field_options {
    my ($ctx, $args) = @_;
    my $plugin = MT->component('AnotherCustomFields');

    # get field info
    my $field = $ctx->stash('field');
    my $tag = $ctx->stash('tag');
    return $ctx->error($plugin->translate('No field for tag [_1]', "MT${tag}"))
        if (!$field);

    # load field options
    init_field_options($field);

    # output
    my @res = ();
    my @options = @{$field->{field_options}};
    if (defined($args->{value})) {
        if (ref $args->{value} ne 'ARRAY') {
            $args->{value} = [ $args->{value} ];
        }
        my %keys = map { $_ => 1 } @{$args->{value}};
        @options = grep { $keys{$_->{option}} == 1 } @options;
    }
    my $count = scalar(@options);
    my $i = 0;
    my $vars = $ctx->{__stash}{vars} ||= {};
    my $tokens  = $ctx->stash('tokens');
    my $builder = $ctx->stash('builder');
    for my $option (@options) {
        local $ctx->{__stash}{acf_option_value} = $option->{option};
        local $ctx->{__stash}{acf_option_label} = $option->{label};
        local $ctx->{__stash}{acf_option_count} = $count;
        local $vars->{__first__}    = !$i;
        local $vars->{__last__}     = ($i == $count - 1);
        local $vars->{__odd__}      = ($i % 2) == 0;
        local $vars->{__even__}     = ($i % 2) == 1;
        local $vars->{__counter__}  = $i + 1;
        defined(my $out = $builder->build($ctx, $tokens))
            or return $ctx->error($builder->errstr);
        push @res, $out;
        $i++;
    }
    my $glue = $args->{glue} || '';
    return join($glue, @res);
}

sub field_option_value {
    my ($ctx, $args) = @_;

    return $ctx->stash('acf_option_value') || '';
}

sub field_option_label {
    my ($ctx, $args) = @_;

    return $ctx->stash('acf_option_label') || '';
}

sub field_option_count {
    my ($ctx, $args) = @_;

    return $ctx->stash('acf_option_count') || '0';
}

1;
