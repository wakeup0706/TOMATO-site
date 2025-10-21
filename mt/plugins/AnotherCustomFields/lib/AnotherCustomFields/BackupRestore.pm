package AnotherCustomFields::BackupRestore;

use strict;
use MT;
use AnotherCustomFields::Util qw( load_field_info );

sub restore {
    my ($cb, $objects, $deferred, $errors, $callback) = @_;
    my $plugin = MT->component('AnotherCustomFields');

    # create asset type list
    require MT::Asset;
    my $asset_types = MT::Asset->class_labels;
    my %asset_types;
    foreach my $asset_type (keys %$asset_types) {
        $asset_type =~ s/(?:.*)\.(.*)/$1/;
        $asset_types{(lc $asset_type)} = 1;
    }

    # find asset ids
    my %assets;
    for my $key (keys %$objects) {
        if ($key =~ /^MT::Asset#(\d+)$/) {
            $assets{$1} = $objects->{$key}->id;
        }
    }

    # restore
    my $app = MT->instance;
    my $restore_classes = $app->registry('acf_restore_classes');
    for my $class (keys %$restore_classes) {
        my @item_fields;
        my $fields = load_field_info($class);
        for my $field (@$fields) {
            push @item_fields, $field->{field_name}
                if ($asset_types{$field->{field_type}});
        }
        if (@item_fields) {
            $callback->($plugin->translate('Restoring item field of [_1]',
                        MT->model($class)->class_label_plural));
            my @check_classes;
            my $i = 0;
            for my $check_class (@{$restore_classes->{$class}}) {
                $check_classes[$i] = '^' . MT->model($check_class) . '#(\d+)$';
                $i++;
            }
            my $count = $i;
            for my $key (keys %$objects) {
                my $found_key;
                for ($i = 0; $i < $count; $i++) {
                    if ($key =~ /$check_classes[$i]/) {
                        $found_key = $1;
                        last;
                    }
                }
                if ($found_key) {
                    my $obj = $objects->{$key};
                    for my $item_field (@item_fields) {
                        $obj->column($item_field, $assets{$obj->column($item_field)});
                    }
                    $obj->save;
                }
            }
            $callback->(MT->translate("Done.") . "\n");
        }
    }
}

1;
