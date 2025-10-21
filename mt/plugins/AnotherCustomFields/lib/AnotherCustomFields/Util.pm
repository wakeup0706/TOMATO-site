package AnotherCustomFields::Util;

use strict;
use base qw( Exporter );
use MT;

our @EXPORT_OK = qw(
    load_field_info check_subclass load_object init_field_options
);

sub load_field_info {
    my $class = shift;
    my $app = MT->instance;

    my @fields;
    my $fields_reg = $app->registry('object_types', $class);
    foreach my $field_list (@$fields_reg) {
        next if (ref $field_list ne 'HASH');
        my $plugin = $field_list->{plugin};
        foreach my $field_name (keys %$field_list) {
            my $field = $field_list->{$field_name};
            next if (ref $field eq 'MT::Plugin');
            next if (ref $field ne 'HASH');
            next if (!$field->{acf});

            $field->{field_plugin} = $plugin;
            $field->{field_name} = $field_name;
            $field->{field_data_type} = $field->{type};
            if (ref $field->{acf} eq 'HASH') {
                foreach (keys %{$field->{acf}}) {
                    $field->{'field_' . $_} = $field->{acf}->{$_};
                }
            }
            for my $fname (qw( blog_id required_blog_id )) {
                if (ref $field->{acf} eq 'HASH' &&
                    $field->{acf}->{$fname}) {
                    my $blog_ids = {};
                    if (ref $field->{acf}->{$fname} eq 'ARRAY') {
                        map { $blog_ids->{$_} = 1; } @{$field->{acf}->{$fname}};
                    }
                    else {
                        map { $blog_ids->{$_} = 1; } (split /\s*,\s*/, $field->{acf}->{$fname});
                    }
                    $field->{'field_' . $fname} = $blog_ids;
                }
            }
            for my $f (qw( label check_label description hint )) {
                my $fname = "field_$f";
                $field->{$fname} = $field->{$fname}->()
                    if (ref $field->{$fname} eq 'CODE');
                $field->{$fname} = $plugin->translate($field->{$fname})
                    if ($field->{$fname});

            }
            $field->{field_default} = $field->{field_default}->()
                if (ref $field->{field_default} eq 'CODE');
            if (ref $field->{field_default} eq 'ARRAY') {
                for (my $i = 0; $i < scalar(@{$field->{field_default}}); $i++) {
                    if (ref $field->{field_default}->[$i] eq 'HASH') {
                        $field->{field_default}->[$i]->{label} = $plugin->translate($field->{field_default}->[$i]->{label})
                            if ($field->{field_default}->[$i]->{label});
                    }
                    else {
                        $field->{field_default}->[$i] = $plugin->translate($field->{field_default}->[$i])
                            if ($field->{field_default}->[$i]);
                    }
                }
            }
            elsif (ref $field->{field_default} eq 'HASH') {
            }
            else {
                $field->{field_default} = $plugin->translate($field->{field_default})
                    if ($field->{field_default});
            }
            for my $f (qw( html_param edit_param pre_save_object set_default set_initial tag_installer save_filter )) {
                $field->{$f} = MT->handler_to_coderef($field->{$f})
                    if ($field->{$f});
            }
#            $field->{inited} = 1;
            push @fields, $field;
        }
    }
    return \@fields;
}

sub check_subclass {
    my ($field, $sub_class) = @_;

    my %field_classes;
    if ($field->{field_class}) {
        if (ref $field->{field_class} eq 'ARRAY') {
            foreach (@{$field->{field_class}}) {
                $field_classes{$_} = 1;
            }
        }
        else {
            $field_classes{$field->{field_class}} = 1;
        }
    }
    return exists $field_classes{$sub_class};
}

sub load_object {
    my ($ctx, $class) = @_;

    my $obj = $ctx->stash($class);
    if (!$obj) {
        my $entry = $ctx->stash('entry');
        if ($class eq 'category') {
            $obj = $entry ? $entry->category : $ctx->stash('archive_category');
        }
        elsif ($class eq 'author') {
            $obj = $entry ? $entry->author : undef;
        }
    }
    return $obj;
}

sub init_field_options {
    my $field = shift;

    my $options = $field->{field_options};
    my $field_plugin = $field->{field_plugin};

    if (ref $options->[0] ne 'HASH') {
        for (my $i = 0; $i < scalar @$options; $i++) {
            my $value = $field_plugin->translate($options->[$i]);
            $options->[$i] = {};
            $options->[$i]->{option} = $value;
            $options->[$i]->{label} = $value;
        }
    }
    else {
        for (my $i = 0; $i < scalar @$options; $i++) {
            $options->[$i]->{label} = $field_plugin->translate($options->[$i]->{label});
        }
    }
}

1;
