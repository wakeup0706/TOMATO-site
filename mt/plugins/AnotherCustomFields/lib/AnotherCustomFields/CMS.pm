package AnotherCustomFields::CMS;

use strict;
use MT::Util qw( encode_html encode_js format_ts );
use File::Spec;
use AnotherCustomFields::Util qw(
    load_field_info check_subclass init_field_options
);

sub load_acf_field_types {
    my $field_types = {
        # single line text
        text => {
            html => q{
<input type="text" name="<mt:var name="field_name" escape="html">" id="<mt:var name="field_id" escape="html">" class="text" value="<mt:var name="field_value" escape="html">" mt:watch-change="1" />
            },
        },
        # multi line text
        textarea => {
            html => q{
<textarea name="<mt:var name="field_name" escape="html">" id="<mt:var name="field_id">" class="text high" mt:watch-change="1"><mt:var name="field_value" escape="html"></textarea>
            },
        },
        # checkbox
        checkbox => {
            html => q{
<input type="hidden" name="<mt:var name="field_name" escape="html">" id="<mt:var name="field_name" escape="html">" value="<mt:var name="field_value">" /><input type="checkbox" name="<mt:var name="field_name" escape="html">_acf" value="1" id="<mt:var name="field_id">_acf"<mt:if name="field_value"> checked="checked"</mt:if> class="cb acf_cb" /><mt:if name="check_label"> <label class="hint" for="<mt:var name="field_id">"><mt:var name="check_label" escape="html"></label></mt:if>
            },
        },
        # select
        select => {
            html => q{
<select name="<mt:var name="field_name" escape="html">" id="<mt:var name="field_id">" class="se" mt:watch-change="1">
    <mt:loop name="option_loop">
        <option value="<mt:var name="option" escape="html">"<mt:if name="is_selected"> selected="selected"</mt:if>><mt:var name="label" escape="html"></option>
    </mt:loop>
</select>
            },
        },
        # radio button
        radio => {
            html => q{
<ul class="custom-field-radio-list">
    <mt:loop name="option_loop">
        <li><input type="radio" name="<mt:var name="field_name" escape="html">" value="<mt:var name="option" escape="html">" id="<mt:var name="field_id">_<mt:var name="__counter__">"<mt:if name="is_selected"> checked="checked"</mt:if> class="rb" /> <label for="<mt:var name="field_id">_<mt:var name="__counter__">"><mt:var name="label" escape="html"></label></li>
    </mt:loop>
</ul>
            },
        },
        # date and time
        datetime => {
            html => q{
<input type="hidden" name="<mt:var name="field_name" escape="html">" value="<mt:var name="field_value" escape="html">" />
<span class="date-time-fields">
    <input type="text" id="d_<mt:var name="field_name" escape="html">" class="entry-date text-date" name="d_<mt:var name="field_name" escape="html">" value="<mt:var name="date" escape="html">" style="width : 10em;" />
    <input type="text" id="t_<mt:var name="field_name" escape="html">" class="entry-time" name="t_<mt:var name="field_name" escape="html">" value="<$mt:var name="time" escape="html"$>" style="width : 10em;" />
</span>
            },
            edit_params => \&edit_datetime,
        },
        # date
        date => {
            html => q{
<span class="date-time-fields">
    <input type="text" id="d_<mt:var name="field_name" escape="html">" class="entry-date text-date" name="d_<mt:var name="field_name" escape="html">" value="<mt:var name="date" escape="html">" style="width : 10em;" />
    <input type="hidden" id="t_<mt:var name="field_name" escape="html">" name="t_<mt:var name="field_name" escape="html">" value="00:00:00" />
</span>
            },
            edit_params => \&edit_datetime,
        },
        # time
        time => {
            html => q{
<input type="hidden" name="<mt:var name="field_name" escape="html">" value="<mt:var name="field_value" escape="html">" />
<span class="date-time-fields">
    <input type="hidden" id="d_<mt:var name="field_name" escape="html">" name="d_<mt:var name="field_name" escape="html">" value="1970-01-01" />
    <input type="text" id="t_<mt:var name="field_name" escape="html">" class="entry-time" name="t_<mt:var name="field_name" escape="html">" value="<$mt:var name="time" escape="html"$>" style="width : 10em;" />
</span>
            },
            edit_params => \&edit_datetime,
        },
        # japanese phone number
        phone_jp => {
            html => q{
<input type="hidden" name="<mt:var name="field_name" escape="html">" value="<mt:var name="field_value" escape="html">" />
<span class="phone-number-fields">
    <input type="text" id="sp_<mt:var name="field_name" escape="html">" class="suburb-prefix-number" name="sp_<mt:var name="field_name" escape="html">" value="<$mt:var name="sp" escape="html"$>" style="width : 5em;" /> -
    <input type="text" id="cp_<mt:var name="field_name" escape="html">" class="city-prefix-number" name="cp_<mt:var name="field_name" escape="html">" value="<$mt:var name="cp" escape="html"$>" style="width : 5em;" /> -
    <input type="text" id="sn_<mt:var name="field_name" escape="html">" class="subscriber-number" name="sn_<mt:var name="field_name" escape="html">" value="<$mt:var name="sn" escape="html"$>" style="width : 5em;" />
</span>
            },
            edit_params => \&edit_phone_jp
        },
        # japanese zip code
        zip_jp => {
            html => q{
<input type="hidden" name="<mt:var name="field_name" escape="html">" value="<mt:var name="field_value" escape="html">" />
<span class="zip-code-fields">
    <input type="text" id="fn_<mt:var name="field_name" escape="html">" class="first-number" name="fn_<mt:var name="field_name" escape="html">" value="<$mt:var name="fn" escape="html"$>" style="width : 5em;" /> -
    <input type="text" id="sn_<mt:var name="field_name" escape="html">" class="second-number" name="sn_<mt:var name="field_name" escape="html">" value="<$mt:var name="sn" escape="html"$>" style="width : 5em;" />
</span>
            },
            edit_params => \&edit_zip_jp
        },
    };

    # define asset htmls
    require MT::Asset;
    my $asset_types = MT::Asset->class_labels;
    my @asset_types = keys %$asset_types;
    foreach my $a_type (@asset_types) {
        my $asset_type = $a_type;
        ($asset_type) = $a_type =~ /^asset\.(\w+)/;
        next unless $asset_type;
        $field_types->{$asset_type} = {
            html => q{
<input name="<mt:var name="field_name" escape="html">" id="<mt:var name="field_id" escape="html">" type="hidden" value="<mt:var name="field_value" escape="html">" /><div id="acf_<mt:var name="field_id">_preview" class="acf_preview">
    <mt:var name="value">
</div>
<div class="actions-bar" style="clear: none;">
    <div class="actions-bar-inner pkg actions">
        <a href="<mt:var name="script_url">?__mode=list_asset&amp;_type=asset&amp;blog_id=<mt:var name="blog_id">&amp;dialog_view=1&amp;<mt:if name="asset_type" ne="asset">filter=class&amp;filter_val=<mt:var name="asset_type">&amp;require_type=<mt:var name="asset_type">&amp;</mt:if>edit_field=acf_<mt:var name="field_id">&amp;asset_select=1'" class="mt-open-dialog"><__trans phrase="Choose [_1]" params="<mt:var name="asset_type_label">"></a>
        <mt:unless var="required">
        <a href="#" id="acf_<mt:var name="field_id" escape="html">_remove_asset"
            <mt:unless var="value">class="hidden"</mt:unless>
            type="submit"
            onclick="acfInsertCustomFieldAsset('', 'acf_<mt:var name="field_id" escape="JS">'); return false;"
            ><__trans phrase="Remove [_1]" params="<mt:var name="asset_type_label">"></a>
        </mt:unless>
    </div>
</div>
            },
            html_params => sub {
                $_[0]->{asset_type}       = $asset_type;
                $_[0]->{asset_type_label} = MT->translate($asset_type);
            },
            edit_params => \&edit_asset,
            no_default => 1,
        };
    }

    return $field_types;
}

sub edit_entry {
    my ($cb, $app, $param, $tmpl) = @_;

    my $blog_id = $app->param('blog_id');
    # load entry prefs setting (show or hide fields)
    my $entry_prefs =
        ($app->param('_type') eq 'entry')
        ? $app->permissions->entry_prefs
        : $app->permissions->page_prefs;
    ($entry_prefs) = split '\|', $entry_prefs;
    my @entry_prefs = split ',', $entry_prefs;
    my (%field_order, %field_show);
    my $last_ptr = 0;
    for (my $i = 0; $i < scalar @entry_prefs; $i++) {
        $field_order{$entry_prefs[$i]} = $i + 1;
        $field_show{$entry_prefs[$i]} = 1;
        $last_ptr = $i + 1;
    }
    $last_ptr += 1;

    # create field html
    my $fields = _create_field_html($app, $param, 'entry', $app->param('_type'))
        or return $app->error($app->errstr);

    # check asset field
    my $asset_flag = 0;
    foreach (@$fields) {
        $asset_flag = 1 if ($_->{asset_type});
        if ($_->{edit_params}) {
            $_->{edit_params}->($_, $cb, $app, $param, $tmpl);
        }
    }

    # add fields to not show
    my $field_loop = $param->{field_loop};
    push @$field_loop, @$fields;
    for (my $i = 0; $i < scalar @$field_loop; $i++) {
        if (!$field_order{$field_loop->[$i]->{field_id}}) {
            $field_order{$field_loop->[$i]->{field_id}} = $last_ptr;
            $last_ptr++;
        }
    }

    # sort fields
    @$field_loop = sort {
        $field_order{$a->{field_id}} <=> $field_order{$b->{field_id}};
    } @$field_loop;

    # set show_field / lock_field
    @$field_loop = map {
        $_->{show_field} = ($field_show{$_->{field_id}} ||
                            $_->{required} ||
                            $_->{required_blog_id}->{$blog_id})
                         ? 1 : 0;
        $_->{show_field} = 0 if ($_->{custom});
        $_->{lock_field} = 1 if ($_->{required} ||
                                 $_->{required_blog_id}->{$blog_id});
        $_;
    } @$field_loop;

    # add acf.js if asset exists
    if ($asset_flag) {
        my $host_node = $tmpl->getElementById('content_fields');
        my $static = $app->static_path;
        my $html = <<HERE;
<script type="text/javascript" src="${static}plugins/AnotherCustomFields/js/acf_asset.js"></script>

HERE
        my $node = $tmpl->createTextNode($html);
        $tmpl->insertAfter($node, $host_node);
    }

    return 1;
}

sub edit_category {
    my ($cb, $app, $param, $tmpl) = @_;
    my $fields = _create_field_html($app, $param, 'category', $app->param('_type'));
    _show_fields($cb, $app, $param, $tmpl, $fields, 'description');
    return 1;
}

sub edit_blog {
    my ($cb, $app, $param, $tmpl) = @_;
    my $fields = _create_field_html($app, $param, 'blog', $app->param('_type'), 1);
    _show_fields($cb, $app, $param, $tmpl, $fields, 'site_path');
    return 1;
}

sub cfg_prefs {
    my ($cb, $app, $param, $tmpl) = @_;
    my $fields = _create_field_html($app, $param, 'blog', $app->param('_type'));
    _show_fields($cb, $app, $param, $tmpl, $fields, 'placeholder1');
    return 1;
}

sub edit_author {
    my ($cb, $app, $param, $tmpl) = @_;
    my $fields = _create_field_html($app, $param, 'author');
    _show_fields($cb, $app, $param, $tmpl, $fields, 'tag_delim');
    return 1;
}

sub edit_asset_adm {
    my ($cb, $app, $param, $tmpl) = @_;
    my $fields = _create_field_html($app, $param, 'asset');
    _show_fields($cb, $app, $param, $tmpl, $fields, 'tags');
    return 1;
}

sub pre_save_entry {
    my ($cb, $app, $entry, $orig_entry) = @_;

    return 1 if ($app->param('__mode') eq 'save_entries' ||
                 $app->param('__mode') eq 'save_pages');
    pre_save_object(@_, 'entry');
    1;
}

sub pre_save_category {
    my ($cb, $app, $cat, $orig_cat) = @_;

    # set default value to new object
    set_default_values(@_, 'category');
    pre_save_object(@_, 'category');
    return 1;
}

sub pre_save_asset {
    my ($cb, $app, $cat, $orig_cat) = @_;

    # set default value to new object
    set_default_values(@_, 'asset');
    pre_save_object(@_, 'asset');
    return 1;
}

sub pre_save_blog {
    my ($cb, $app, $blog, $orig_blog) = @_;

    return 1 if ($app->param('cfg_screen') ne 'cfg_prefs');
    pre_save_object(@_, 'blog');
    return 1;
}

sub pre_save_author {
    my ($cb, $app, $blog, $orig_blog) = @_;

    pre_save_object(@_, 'author');
    return 1;
}

sub set_default_values {
    my ($cb, $app, $obj, $orig_obj, $class) = @_;

    if (!$obj->exists) {
        my $fields = load_field_info($class);
        for my $field (@$fields) {
            my $field_name = $field->{field_name};
            if ($field->{field_default} && !$obj->column($field->{field_name})) {
                $obj->column($field_name, $field->{field_default});
                my $default = $field->{field_default};
                if ($field->{field_type} eq 'datetime' ||
                    $field->{field_type} eq 'date' ||
                    $field->{field_type} eq 'time') {
                    if ($field->{field_type} eq 'date') {
                        $default .= ' 00:00:00';
                    }
                    elsif ($field->{field_type} eq 'time') {
                        $default = '1970-01-01 ' . $default;
                    }
                    $default =~ m!^(\d{4})-(\d{1,2})-(\d{1,2})\s+(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$!;
                    $app->param("d_${field_name}", "$1-$2-$3");
                    $app->param("t_${field_name}", "$4:$5:$6");
                }
                elsif ($field->{field_type} eq 'phone_jp') {
                    my @phone_part = split '-', $default;
                    $app->param("sp_${field_name}", $phone_part[0]);
                    $app->param("cp_${field_name}", $phone_part[1]);
                    $app->param("sn_${field_name}", $phone_part[2]);
                }
                elsif ($field->{field_type} eq 'zip_jp') {
                    my @zip_part = split '-', $default;
                    $app->param("fn_${field_name}", $zip_part[0]);
                    $app->param("sn_${field_name}", $zip_part[1]);
                }
            }
        }
    }
}

sub pre_save_object {
    my ($cb, $app, $obj, $orig_obj, $class) = @_;

    my $fields = load_field_info($class);
    for my $field (@$fields) {
        my $field_name = $field->{field_name};
        # datetime field
        if ($field->{pre_save_object}) {
            $field->{pre_save_object}->($cb, $app, $obj, $orig_obj, $class, $field);
        }
        elsif ($field->{field_type} eq 'datetime' ||
            $field->{field_type} eq 'date' ||
            $field->{field_type} eq 'time') {
            my $dt = $app->param('d_' . $field_name);
            my $tm = $app->param('t_' . $field_name);
            if ($dt && $tm) {
                my $t = $dt . ' ' . $tm;
                $t =~ m!^(\d{4})-(\d{1,2})-(\d{1,2})\s+(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$!;
                my $ts = sprintf "%04d%02d%02d%02d%02d%02d", $1, $2, $3, $4, $5, ( $6 || 0 );
                $obj->column($field_name, $ts);
            }
            else {
                $obj->column($field_name, undef);
            }
        }
        # item field
        elsif ($field->{field_type} eq 'image' ||
               $field->{field_type} eq 'audio' ||
               $field->{field_type} eq 'video' ||
               $field->{field_type} eq 'file') {
            $obj->column($field_name, undef) if (!$app->param($field_name));
        }
        # numeric field
        elsif ($field->{field_data_type} eq 'integer' ||
               $field->{field_data_type} eq 'float') {
            if ($field->{field_save_null}) {
                $obj->column($field_name, undef) if ($app->param($field_name) eq '');
            }
            else {
                $obj->column($field_name, 0) if (!$app->param($field_name));
            }
        }
        # japan phone number field
        elsif ($field->{field_type} eq 'phone_jp') {
            my $sp = $app->param('sp_' . $field_name);
            my $cp = $app->param('cp_' . $field_name);
            my $sn = $app->param('sn_' . $field_name);
            if ($sp && $cp && $sn) {
                $obj->column($field_name, "${sp}-${cp}-${sn}");
            }
            else {
                $obj->column($field_name, undef);
            }
        }
        # japan zip code field
        elsif ($field->{field_type} eq 'zip_jp') {
            my $fn = $app->param('fn_' . $field_name);
            my $sn = $app->param('sn_' . $field_name);
            if ($fn && $sn) {
                $obj->column($field_name, "${fn}-${sn}");
            }
            else {
                $obj->column($field_name, undef);
            }
        }
    }
    return 1;
}

sub save_filter {
    my ($eh, $app) = @_;
    my $plugin = MT->component('AnotherCustomFields');

    my $class = $app->param('_type');
    my $blog_id = $app->param('blog_id');
    my $q = $app->param;
    my $fields = load_field_info($class);
    my $html_reg = $app->registry('acf_field_types');
    for my $field (@$fields) {
        my $field_name = $field->{field_name};
        my $field_type = $field->{field_type};

        # field specific filter
        if ($field->{save_filter}) {
            return if (!$field->{save_filter}->($eh, $app, $field));
        }
        # type specific filter
        elsif ($html_reg->{$field_type}->{save_filter}) {
            return if (!$html_reg->{$field_type}->{save_filter}->($eh, $app, $field));
        }
        # datetime field
        elsif ($field_type eq 'datetime' ||
            $field_type eq 'date' ||
            $field_type eq 'time') {
            my $dt = $app->param('d_' . $field_name);
            my $tm = $app->param('t_' . $field_name);
            my $ts = '';
            if (
                   ($field_type eq 'datetime' && ($dt || $tm))
                   ||
                   ($field_type eq 'date' && $dt)
                   ||
                   ($field_type eq 'time' && $tm)
               ) {
                my $t = $dt . ' ' . $tm;

                # check ilregular format
                unless ($t =~ m!^(\d{4})-(\d{1,2})-(\d{1,2})\s+(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$!) {
                    my $errmsg;
                    if ($field_type eq 'datetime') {
                        $errmsg = "Field '[_1]' must be in the format YY-MM-DD HH:MM:SS.";
                    }
                    elsif ($field_type eq 'date') {
                        $errmsg = "Field '[_1]' must be in the format YY-MM-DD.";
                    }
                    elsif ($field_type eq 'time') {
                        $errmsg = "Field '[_1]' must be in the format HH:MM:SS.";
                    }
                    return $eh->error($plugin->translate($errmsg, $field->{field_label}));
                }

                # check real date
                my $s = $6 || 0;
                return $eh->error($plugin->translate("Invalid date '[_1]'; dates should be real dates.", $t))
                    if (
                       $s > 59
                    || $s < 0
                    || $5 > 59
                    || $5 < 0
                    || $4 > 23
                    || $4 < 0
                    || $2 > 12
                    || $2 < 1
                    || $3 < 1
                    || (MT::Util::days_in($2, $1) < $3
                        && !MT::Util::leap_day($0, $1, $2))
                    );
                $ts = sprintf "%04d%02d%02d%02d%02d%02d", $1, $2, $3, $4, $5, $s;
                $q->param($field_name, $ts);
            }
        }
        # phone_jp field
        elsif ($field_type eq 'phone_jp') {
            my $sp = $app->param('sp_' . $field_name);
            my $cp = $app->param('cp_' . $field_name);
            my $sn = $app->param('sn_' . $field_name);
            if ($sp || $cp || $sn) {
                my $phone_number = $sp . '-' . $cp . '-' . $sn;
                unless ($phone_number =~ m!^0\d+\-\d+\-\d+$!) {
                    return $eh->error($plugin->translate("Invalid phone number '[_1]'", $phone_number));
                }
                $q->param($field_name, $phone_number);
            }
        }
        # zip_jp field
        elsif ($field_type eq 'zip_jp') {
            my $fn = $app->param('fn_' . $field_name);
            my $sn = $app->param('sn_' . $field_name);
            if ($fn || $sn) {
                my $zip_code = $fn . '-' . $sn;
                unless ($zip_code =~ m!^\d{3}-\d{4}$!) {
                    return $eh->error($plugin->translate("Invalid zip code '[_1]'", $zip_code));
                }
                $q->param($field_name, $zip_code);
            }
        }

        # required field
        my $required = 0;
        if ($field->{field_required} &&
            (!defined($field->{field_blog_id}) ||
             $field->{field_blog_id}->{$blog_id})) {
            $required = 1;
        }
        elsif ($field->{field_required_blog_id} &&
               $field->{field_required_blog_id}->{$blog_id}) {
            $required = 1;
            if ($app->mode eq 'save' &&
                ($app->param('_type') eq 'blog' ||
                 $app->param('_type') eq 'website') &&
                !$app->param('id')) {
                $required = 0;
            }
        }
        if ($required) {
            return $eh->error($plugin->translate("Field '[_1]' is required to set value.", $field->{field_label}))
                if (
                    (
                        $html_reg->{$field_type}->{required_filter} &&
                        !$html_reg->{$field_type}->{required_filter}->($app, $field)
                    )
                    ||
                    (
                        (
                            $field_type eq 'select' ||
                            $field_type eq 'checkbox' ||
                            $field_type eq 'radio'
                        )
                        &&
                        !defined $q->param($field_name)
                    )
                    ||
                    (
                        (
                            $field_type ne 'select' &&
                            $field_type ne 'checkbox' &&
                            $field_type ne 'radio'
                        )
                        &&
                        (
                            !defined $q->param($field_name) ||
                            $q->param($field_name) eq ''
                        )
                    )
                );
        }
    }
    return 1;
}

sub add_header {
    my ($cb, $app, $param, $tmpl) = @_;

    # search <mt:var name="html_head">
    my $elements = $tmpl->getElementsByTagName('var');
    my ($head_node, $js_node);
    for my $element (@$elements) {
        if ($element->attributes->{name} eq 'html_head') {
            $head_node = $element;
        }
        elsif ($element->attributes->{name} eq 'js_include') {
            $js_node = $element;
        }
    }

    # append another plugin js / css
    $app->run_callbacks(
        'acf_append_header', $app, $param, $tmpl,
        {
            html_head => $head_node,
            js_include => $js_node,
        }
    );
}

sub add_footer {
    my ($cb, $app, $param, $tmpl) = @_;

    # search <mt:var name="jq_js_include">
    my $elements = $tmpl->getElementsByTagName('var');
    my $host_node;
    for my $element (@$elements) {
        if ($element->attributes->{name} eq 'jq_js_include') {
            $host_node = $element;
            last;
        }
    }

    # append js
    if ($host_node) {
        my $node = $tmpl->createElement('setvarblock', { 'name' => 'jq_js_include', 'append' => 1 });
        my $add_tmpl = <<HERE;
jQuery('.acf_cb').bind("change", function() {
    var chk = jQuery(this);
    var id = chk.attr('id');
    id = id.substr(0, id.length - 4);
    var checked = chk.attr('checked');
    jQuery('#' + id).val(checked ? 1 : 0);
});

HERE
        $node->innerHTML($add_tmpl);
        $tmpl->insertBefore($node, $host_node);
    }

    # append another plugin js
    $app->run_callbacks(
        'acf_append_footer', $app, $param, $tmpl,
        {
            jq_js_include => $host_node,
        }
    );
}

sub asset_insert {
    my ($cb, $app, $param, $tmpl) = @_;

    return 1 unless $app->param('edit_field') =~ /^acf_(.*)$/;

    my $block = $tmpl->getElementById('insert_script');
    return 1 unless $block;
    my $preview_html = '';
    my $ctx = $tmpl->context;
    my $asset_id = 0;
    if (my $asset = $ctx->stash('asset')) {
        if ($asset->class_type eq 'image') {
            my $view = encode_js($app->translate("View image"));
            $preview_html
                = qq{<a href="<mt:asseturl>" target="_blank" title="$view"><img src="<mt:assetthumbnailurl width="240" height="240">" alt="" /></a>};
        }
        $asset_id = $asset->id;
    }
    $block->innerHTML(
        qq{top.acfInsertCustomFieldAsset('<mt:var name="upload_html" escape="js">', '<mt:var name="edit_field" escape="js">', '$preview_html', $asset_id) }
    );
}

sub preview {
    my ( $cb, $app, $obj, $data ) = @_;
    my $q = $app->param;

    return if ($app->param('__mode') ne 'preview_entry');
    my $fields = load_field_info('entry');
    for my $field (@$fields) {
        my $field_name = $field->{field_name};
        my $field_type = $field->{field_type};
        if ($field_type eq 'datetime' ||
            $field_type eq 'date' ||
            $field_type eq 'time') {
            my $dt = $app->param("d_${field_name}");
            $dt = '1970-01-01' if $dt eq '';
            my $tm = $app->param("t_${field_name}");
            $tm = '00:00:00' if $tm eq '';
            push @$data, { data_name => "d_${field_name}",
                           data_value => $dt };
            push @$data, { data_name => "t_${field_name}",
                           data_value => $tm };
            my $t = $dt . ' ' . $tm;
            my $ts = '19700101000000';
            if ($t =~ m!^(\d{4})-(\d{1,2})-(\d{1,2})\s+(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$!) {
                my $s = $6 || 0;
                $ts = sprintf "%04d%02d%02d%02d%02d%02d", $1, $2, $3, $4, $5, $s;
            }
            push @$data, { data_name => $field_name, data_value => $ts };
            $obj->column($field_name, $ts);
        }
        elsif ($field_type eq 'phone_jp') {
            my $sp = $app->param("sp_${field_name}");
            my $cp = $app->param("cp_${field_name}");
            my $sn = $app->param("sn_${field_name}");
            push @$data, { data_name => "sp_${field_name}",
                           data_value => $sp };
            push @$data, { data_name => "cp_${field_name}",
                           data_value => $cp };
            push @$data, { data_name => "sn_${field_name}",
                           data_value => $sn };
            push @$data, { data_name => $field_name,
                           data_value => "${sp}-${cp}-${sn}" };
            $obj->column($field_name, "${sp}-${cp}-${sn}");
        }
        elsif ($field_type eq 'zip_jp') {
            my $fn = $app->param("fn_${field_name}");
            my $sn = $app->param("sn_${field_name}");
            push @$data, { data_name => "fn_${field_name}",
                           data_value => $fn };
            push @$data, { data_name => "sn_${field_name}",
                           data_value => $sn };
            push @$data, { data_name => $field_name,
                           data_value => "${fn}-${sn}" };
            $obj->column($field_name, "${fn}-${sn}");
        }
    }
}

# edit params for datetime field
sub edit_datetime {
    my ($field, $cb, $app, $param, $tmpl) = @_;

    my $field_name = $field->{field_name};
    if ($app->param('_preview_file')) {
        # back from preview
        $field->{date} = $app->param("d_${field_name}");
        $field->{time} = $app->param("t_${field_name}");
    }
    else {
        # saved object
        my $ts = $field->{field_value};
        my $lang = $app->user ? $app->user->preferred_language : undef;
        return if !$ts;
        my $blog = $app->blog;
        $field->{date} = format_ts("%Y-%m-%d", $ts, $blog, $lang);
        $field->{time} = format_ts("%H:%M:%S", $ts, $blog, $lang);
    }
}

# edit params for japan phone number
sub edit_phone_jp {
    my ($field, $cb, $app, $param, $tmpl) = @_;

    my $field_name = $field->{field_name};
    if ($app->param('_preview_file')) {
        # back from preview
        $field->{sp} = $app->param("sp_${field_name}");
        $field->{cp} = $app->param("cp_${field_name}");
        $field->{sn} = $app->param("sn_${field_name}");
    }
    else {
        # saved object
        my $phone_number = $field->{field_value};
        my @phone_part = split '-', $phone_number;
        $field->{sp} = $phone_part[0];
        $field->{cp} = $phone_part[1];
        $field->{sn} = $phone_part[2];
    }
}

# edit params for japan phone number
sub edit_zip_jp {
    my ($field, $cb, $app, $param, $tmpl) = @_;

    my $field_name = $field->{field_name};
    if ($app->param('_preview_file')) {
        # back from preview
        $field->{fn} = $app->param("fn_${field_name}");
        $field->{sn} = $app->param("sn_${field_name}");
    }
    else {
        # saved object
        my $zip_code = $field->{field_value};
        my @zip_part = split '-', $zip_code;
        $field->{fn} = $zip_part[0];
        $field->{sn} = $zip_part[1];
    }
}

# edit params for asset
sub edit_asset {
    my ($field, $cb, $app, $param, $tmpl) = @_;

    my $plugin = $cb->plugin;
    my $field_name = $field->{field_name};

    # load asset
    my $asset_id = $param->{$field_name};
    my $asset;
    if ($asset_id) {
        $asset = MT->model('asset')->load($asset_id)
            or $param->{$field_name} = '';
    }

    # create asset link
    if ($asset) {
        my $t = MT::Template->new(
            type => 'scalarref',
        );
        my $ctx = $t->context;
        $ctx->stash('asset', $asset);
        my $html;
        if ($asset->class_type eq 'image') {
            my $view = $app->translate("View image");
            my $text = <<HERE;
<a href="<mt:asseturl>" target="_blank" title="$view"><img src="<mt:assetthumbnailurl width="240" height="240">" alt="" /></a>
HERE
            $t->text($text);
            $html = $t->output()
                or return $app->error('Edit asset error : [_1]', $field->{field_label});
        }
        else {
            $html = $asset->as_html;
        }
        $field->{value} = $html;
    }
    else {
        $field->{value} = '';
    }
}

sub _create_field_html {
    my ($app, $param, $class, $sub_class, $no_asset) = @_;
    my $plugin = MT->component('AnotherCustomFields');

    # check asset type
    require MT::Asset;
    my $asset_types = MT::Asset->class_labels;
    my @asset_types = keys %$asset_types;
    my %asset_types;
    foreach my $a_type (@asset_types) {
        my $asset_type = $a_type;
        ($asset_type) = $a_type =~ /^asset\.(\w+)/;
        $asset_types{$asset_type} = 1 if ($asset_type);
    }

    my @data = ();
    my $html_reg = $app->registry('acf_field_types');
    my $fields = load_field_info($class);
    for my $field (@$fields) {
        # check field type
        my $field_type = $field->{field_type} || '';
        next if (!$field_type);
        next if ($no_asset && $asset_types{$field_type});
        unless (defined($html_reg->{$field_type})) {
            return $app->error($plugin->translate("Invalid field type '[_1]'. Maybe plugin for field type '[_1]' is not installed.", $field_type));
        }

        # check blog id
        my $blog = $app->blog;
        my $blog_id = $blog ? $blog->id : 0;
        if ($field->{field_blog_id}) {
            next if (!$field->{field_blog_id}->{$blog_id});
        }

        # check sub class
        my $field_name = $field->{field_name};
        if ($field->{field_class} && $sub_class) {
            next if (!check_subclass($field, $sub_class));
        }

        # create html
        my $html = $html_reg->{$field_type}->{html};
        my $html_plugin = MT->component($html_reg->{$field_type}->{plugin}->id);
        $html = $html_plugin->translate_templatized($html);
        my $field_label = $field->{field_label} || $field_name;
        $field_label = $field_label->() if (ref $field_label eq 'CODE');

        # create option loop
        my $option_loop;
        if ($field_type eq 'select' ||
            $field_type eq 'radio') {
            init_field_options($field);
            $option_loop = $field->{field_options};
            for (my $i = 0; $i < scalar @$option_loop; $i++) {
                $option_loop->[$i]->{is_selected} = 1
                    if (($app->param('id') &&
                         $param->{$field_name} eq $option_loop->[$i]->{option})
                        ||
                        (!$app->param('id') &&
                         $field->{field_default} eq $option_loop->[$i]->{option})
                    );
            }
        }

        # set label class
        my $label_class =
            ($field->{field_label_class}) ? $field->{field_label_class} :
            ($class eq 'entry') ? 'top-label' : 'left-label';

        # set data
        $blog_id = $app->param('blog_id');
        my $required;
        if ($field->{field_required}) {
            $required = 1;
        }
        elsif ($field->{field_required_blog_id} &&
               $field->{field_required_blog_id}->{$blog_id}) {
            $required = 1;
            if ($app->mode eq 'view' && 
                ($app->param('_type') eq 'blog' ||
                 $app->param('_type') eq 'website')) {
                $required = 0;
            }
        }
        my $field_data = {
            id => $field_name,
            field_label => $field_label,
            label_class => $label_class,
            field_id => $field_name,
            field_name => $field_name,
            field_type => $field_type,
            description => $field->{field_hint},
            show_hint => $field->{field_hint} ? 1 : 0,
            check_label => $field->{field_check_label},
            field_value => $param->{$field_name},
            field_html => $html,
            option_loop => $option_loop,
            show_field => $field->{field_custom} ? 0 : 1,
            order => $field->{field_order},
            required => $required,
            required_blog_id => $field->{field_required_blog_id},
            edit_params => $html_reg->{$field_type}->{edit_params},
            custom => $field->{field_custom},
            group => $field->{field_group},
            orig_field => $field,
        };

        # set initial values
        if (!$app->param('id') &&
            !$app->param('_preview_file') &&
            !$field->{field_default} &&
            $html_reg->{$field_type}->{set_initial}) {
            $html_reg->{$field_type}->{set_initial}->(
                $field_data, $field, $param,
                {
                    class => $class,
                    sub_class => $sub_class,
                    no_asset => $no_asset
                },
            );
        }

        # set default values
        if (!$app->param('id') &&
            !$app->param('_preview_file') &&
            $field->{field_default} &&
            !$html_reg->{$field_type}->{no_default}) {
            if ($html_reg->{$field_type}->{set_default}) {
                $html_reg->{$field_type}->{set_default}->(
                    $field_data, $field, $param,
                    {
                        class => $class,
                        sub_class => $sub_class,
                        no_asset => $no_asset
                    },
                );
            }
            elsif ($field->{field_type} eq 'date') {
                $field_data->{field_value} = $field->{field_default} . ' 00:00:00';
            }
            elsif ($field->{field_type} eq 'time') {
                $field_data->{field_value} = '1970-01-01 ' . $field->{field_default};
            }
            else {
                $field_data->{field_value} = $field->{field_default};
            }
        }

        # set html params
        $html_reg->{$field_type}->{html_params}->(
            $field_data, $field, $param,
            {
                class => $class,
                sub_class => $sub_class,
                no_asset => $no_asset
            },
        )
            if ($html_reg->{$field_type}->{html_params});
        push @data, $field_data;
    }
    return \@data;
}

sub _show_fields {
    my ($cb, $app, $param, $tmpl, $fields, $host_id, $set_only) = @_;
    my $plugin = MT->component('AnotherCustomFields');
    my $blog = $app->blog;

    require MT::Template;
    my $is_asset = 0;
    for my $field (@$fields) {
        my $field_tmpl = $field->{field_html};
        $field->{script_url} = $app->mt_uri;
        $field->{blog_id} = $blog ? $blog->id : 0;
        my $t = MT::Template->new(
            type => 'scalarref',
        );
        $t->text($field_tmpl);
        if ($field->{edit_params}) {
            $field->{edit_params}->($field, $cb, $app, $param, $tmpl);
        }
        $t->param($field);
        my $html = $t->output()
            or die $t->errstr;
        $field->{field_html} = $html;
        $is_asset = 1 if ($field->{asset_type});
    }
    @$fields = sort {
        $a->{order} <=> $b->{order}
    } @$fields;
    $param->{acf_is_asset} = $is_asset;
    return if ($set_only);

    my $host_node = $tmpl->getElementById($host_id);
    my $fields_tmpl
        = File::Spec->catdir($plugin->path, 'tmpl', 'fields_html.tmpl');
    my $node = $tmpl->createElement(
                   'include',
                   {
                       name => $fields_tmpl,
                       component => 'AnotherCustomFields',
                   }
               );
    $param->{acf_fields} = $fields;
    $tmpl->insertAfter($node, $host_node);
}

1;
