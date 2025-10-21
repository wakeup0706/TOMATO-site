package SkeletonCart::App;

use strict;
use warnings;
use MT;

use constant USE_SORTABLE_FIELD => 0;

sub is_mt42 {
    return (substr(MT->version_number, 0, 3) eq '4.2');
}

sub is_mt43 {
    return (substr(MT->version_number, 0, 3) eq '4.3');
}

sub is_mt5 {
    return (substr(MT->version_number, 0, 2) eq '5.');
}

sub is_mt51 {
    return (substr(MT->version_number, 0, 3) eq '5.1');
}

sub is_mt52 {
    return (substr(MT->version_number, 0, 3) eq '5.2');
}

sub is_mt6 {
    return (substr(MT->version_number, 0, 2) eq '6.');
}

sub is_mt5_or_later {
    return (substr(MT->version_number, 0, 1) >= 5);
}

sub _get_config_value {
    my ($key, $blog_id) = @_;
    return unless $key;
    if(!$blog_id) {
        my $blog = MT->instance->blog
            or return;
        $blog_id = $blog->id;
    }
    my $plugin = MT->component('SkeletonCartConnector');
    return $plugin->get_config_value($key, 'blog:' . $blog_id);
}

sub _get_func_name {
    my $name = (caller(1))[3];
    $name =~ s/.*:://;
    return $name;
}

sub enabled {
    return _get_config_value(_get_func_name(), @_);
}

sub stock_enabled {
    return _get_config_value(_get_func_name(), @_);
}

sub install_dir {
    return _get_config_value(_get_func_name(), @_);
}

sub use_entry_id {
    return _get_config_value(_get_func_name(), @_);
}

sub use_item_option_field_1 {
    return _get_config_value(_get_func_name(), @_);
}

sub use_item_option_field_2 {
    return _get_config_value(_get_func_name(), @_);
}

sub use_item_option_field_3 {
    return _get_config_value(_get_func_name(), @_);
}

sub use_item_option_field_4 {
    return _get_config_value(_get_func_name(), @_);
}

sub use_item_option_field_5 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_number_1 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_number_2 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_number_3 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_number_4 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_number_5 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_label_1 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_label_2 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_label_3 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_label_4 {
    return _get_config_value(_get_func_name(), @_);
}

sub item_option_label_5 {
    return _get_config_value(_get_func_name(), @_);
}

sub use_item_weight {
    return _get_config_value(_get_func_name(), @_);
}

sub use_dynamic_block {
    return _get_config_value(_get_func_name(), @_);
}

sub _hdlr_id {
    my ($ctx, $args) = @_;
    my $entry = $ctx->stash('entry')
        or return $ctx->_no_entry_error();
    my $value = use_entry_id() ? $entry->id : $entry->item_id;
    return defined $value ? $value : '';
}

sub _get_item_value {
    my ($key, $ctx, $args) = @_;
    return '' unless $key;
    my $entry = $ctx->stash('entry')
        or return $ctx->_no_entry_error();
    my $value = $entry->column("item_$key");
    return defined $value ? $value : '';
}

sub _hdlr_name {
    return _get_item_value('name', @_);
}

sub _hdlr_price {
    return _get_item_value('price', @_);
}

sub _hdlr_stock {
    return _get_item_value('stock', @_);
}

sub _hdlr_stock_message {
    return _get_item_value('stock_message', @_);
}

sub _hdlr_stock_quantity {
    return _get_item_value('stock_quantity', @_);
}

sub _hdlr_item_real_stock_quantity {
    my ( $ctx, $args ) = @_;
    my $use_dynamic_block = (enabled() && stock_enabled() && use_dynamic_block());
    return '' unless $use_dynamic_block;

    my $entry = $ctx->stash('entry')
      or return $ctx->_no_entry_error();
    my $entry_ids = $ctx->stash('skeletoncart_entry_ids') || [];
    unless(grep { $_ eq $entry->id } @$entry_ids) {
        push @$entry_ids, $entry->id;
        $ctx->stash( 'skeletoncart_entry_ids', $entry_ids );
    }
    my $output = '';
    if($args->{nophpwrap}) {
        $output = '$item_stock_quantity[' . $entry->id . ']';
    }
    else {
        $output = '<?php echo($item_stock_quantity[' . $entry->id . ']); ?>';
    }
    return $output;
}

sub _hdlr_if_item_real_stock_quantity {
    my ($ctx, $args, $cond) = @_;
    my $use_dynamic_block = (enabled() && stock_enabled() && use_dynamic_block());
    return '' unless $use_dynamic_block;

    my $entry = $ctx->stash('entry')
      or return $ctx->_no_entry_error();
    my $entry_ids = $ctx->stash('skeletoncart_entry_ids') || [];
    unless(grep { $_ eq $entry->id } @$entry_ids) {
        push @$entry_ids, $entry->id;
        $ctx->stash( 'skeletoncart_entry_ids', $entry_ids );
    }

    my @ops = qw(eq ne gt lt ge le);
    my %op_map = (eq => '==', ne => '!=', gt => '>', lt => '<', ge => '>=', le => '<=');
    my $operator = '>';
    my $operand = 0;
    my $numeric = qr/^[-]?[0-9]+(\.[0-9]+)?$/;
    foreach my $op (@ops) {
        if(exists $args->{$op}) {
            $operand = $args->{$op};
            $operator = $op_map{$op};
            next;
        }
    }
    unless($operand =~ m/$numeric/) {
        $operator = '==';
    }

    my $if_sentense = '<?php if($item_stock_quantity['.$entry->id.'] ' . "$operator $operand" . ") { ?>\n";
    my $else_sentense = "<?php  } else { ?>\n";
    my $endif_sentense = "<?php } ?>\n";

    my $if_block = $ctx->slurp(@_);
    my $else_block = $ctx->else();
    my $out = $if_sentense . $if_block;
    if(defined $else_block) {
        $out .= $else_sentense . $else_block;
    }
    $out .= $endif_sentense;
    return $out;
}

sub _hdlr_group_id {
    return _get_item_value('group_id', @_);
}

sub _hdlr_scdir {
    my ($ctx, $args) = @_;
    my $dir = install_dir();
    return defined $dir ? $dir : '';
}

sub _hdlr_weight {
    my ($ctx, $args) = @_;
    my $entry = $ctx->stash('entry')
        or return $ctx->_no_entry_error();
    my $value = use_item_weight() ? $entry->item_weight : '';
    return $value;
}

sub _hdlr_if_use_dynamick_block {
    my ($ctx, $args, $cond) = @_;
    my $use_dynamic_block = (enabled() && stock_enabled() && use_dynamic_block());
    return $use_dynamic_block;
}

sub _hdlr_dynamic_block {
    my ($ctx, $args, $cond) = @_;
    my $use_dynamic_block = (enabled() && stock_enabled() && use_dynamic_block());
    return '' unless $use_dynamic_block;
    my $vars = $ctx->{__stash}{vars};
    $vars->{skeletoncart_dynamic_block} = $use_dynamic_block;
    my $out = $ctx->slurp($args, $cond);
    return defined $out ? $out : '';
}

sub _make_option_field {
    my ($n, $ctx, $args) = @_;
    no strict 'refs';
    return '' unless $n
        && defined &{"use_item_option_field_$n"}
            && &{"use_item_option_field_$n"}();
    my $entry = $ctx->stash('entry')
        or return $ctx->_no_entry_error();
    my $str = $entry->column("item_option_field_$n");
    $str =~ s/,//g;
    $str =~ s/\r//g;
    $str =~ s/\n/,/g;
    my @list = split(/,/, $str);
    return '' unless @list;
    return '' unless defined &{"item_option_number_$n"};
    require MT::Util;
    my $number = &{"item_option_number_$n"}();
    my $select = '<select name="cart_item_opt'. MT::Util::encode_html($number) .'">';
    foreach my $item (@list){
        $item = MT::Util::encode_html($item);
        $select .= '<option value="'.$item.'">'.$item.'</option>'."\n";
    }
    $select .= '</select>';
    return $select;
}

sub _hdlr_option_field_1 {
    return _make_option_field(1, @_);
}

sub _hdlr_option_field_2 {
    return _make_option_field(2, @_);
}

sub _hdlr_option_field_3 {
    return _make_option_field(3, @_);
}

sub _hdlr_option_field_4 {
    return _make_option_field(4, @_);
}

sub _hdlr_option_field_5 {
    return _make_option_field(5, @_);
}

sub _hdlr_option_label_1 {
    my $label = item_option_label_1();
    return defined $label ? $label : '';
}

sub _hdlr_option_label_2 {
    my $label = item_option_label_2();
    return defined $label ? $label : '';
}

sub _hdlr_option_label_3 {
    my $label = item_option_label_3();
    return defined $label ? $label : '';
}

sub _hdlr_option_label_4 {
    my $label = item_option_label_4();
    return defined $label ? $label : '';
}

sub _hdlr_option_label_5 {
    my $label = item_option_label_5();
    return defined $label ? $label : '';
}

my @ITEMS = qw/id name price
               option_field_1 option_field_2 option_field_3
               option_field_4 option_field_5
               group_id
               stock stock_message quantity weight/;

my %ITEMS = (
    id => {
        html => <<'HTML',
<input type="text" class="short full" name="item_id" id="item_id" value="<mt:var name="item_id" escape="html">" mt:watch-change="1" autocomplete="off" /><br />
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="When there is not ItemID, the item information block is not displayed."></__trans_section></span>
HTML
        label => 'ItemID',
        condition => sub {
            !use_entry_id();
        },
    },
    name => {
        html => <<'HTML',
<input type="text" name="item_name" id="item_name" class="full-width short full" value="<mt:var name="item_name" escape="html">" mt:watch-change="1" autocomplete="off" />
HTML
        label => 'ItemNAME',
    },
    price => {
        html => <<'HTML',
<input type="text" class="short full" name="item_price" id="item_price" value="<mt:var name="item_price" escape="html">" mt:watch-change="1" autocomplete="off" />
HTML
        label => 'ItemPRICE',
    },
    option_field_1 => {
        html => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            my $innerHTML = <<HTML;
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="If you use Item Option, Please fill in one line with one value."></__trans_section></span><div><textarea rows="3" cols="18" class="text full low full-width" name="item_option_field_1" id="item_option_field_1"><mt:var name="item_option_field_1"></textarea></div>
HTML
        },
        label => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            $plugin->get_config_value("item_option_label_1", 'blog:'.$blog_id );
        },
        condition => sub {
            use_item_option_field_1();
        },
    },
    option_field_2 => {
        html => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            my $innerHTML = <<HTML;
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="If you use Item Option, Please fill in one line with one value."></__trans_section></span><div><textarea rows="3" cols="18" class="text full low full-width" name="item_option_field_2" id="item_option_field_2"><mt:var name="item_option_field_2"></textarea></div>
HTML
        },
        label => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            $plugin->get_config_value("item_option_label_2", 'blog:'.$blog_id );
        },
        condition => sub {
            use_item_option_field_2();
        },
    },
    option_field_3 => {
        html => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            my $innerHTML = <<HTML;
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="If you use Item Option, Please fill in one line with one value."></__trans_section></span><div><textarea rows="3" cols="18" class="text full low full-width" name="item_option_field_3" id="item_option_field_3"><mt:var name="item_option_field_3"></textarea></div>
HTML
        },
        label => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            $plugin->get_config_value("item_option_label_3", 'blog:'.$blog_id );
        },
        condition => sub {
            use_item_option_field_3();
        },
    },
    option_field_4 => {
        html => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            my $innerHTML = <<HTML;
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="If you use Item Option, Please fill in one line with one value."></__trans_section></span><div><textarea rows="3" cols="18" class="text full low full-width" name="item_option_field_4" id="item_option_field_4"><mt:var name="item_option_field_4"></textarea></div>
HTML
        },
        label => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            $plugin->get_config_value("item_option_label_4", 'blog:'.$blog_id );
        },
        condition => sub {
            use_item_option_field_4();
        },
    },
    option_field_5 => {
        html => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            my $innerHTML = <<HTML;
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="If you use Item Option, Please fill in one line with one value."></__trans_section></span><div><textarea rows="3" cols="18" class="text full low full-width" name="item_option_field_5" id="item_option_field_5"><mt:var name="item_option_field_5"></textarea></div>
HTML
        },
        label => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            $plugin->get_config_value("item_option_label_5", 'blog:'.$blog_id );
        },
        condition => sub {
            use_item_option_field_5();
        },
    },
    group_id => {
        html => sub {
            my ($plugin, $app, $param, $tmpl) = @_;
            my $blog_id = $app->blog->id;
            my $innerHTML = '';
            foreach my $n (1..5) {
                my $label = $plugin->get_config_value("group_label_$n", 'blog:'.$blog_id );
                my $html = <<HTML;
<input type="radio" id="$n" name="item_group_id" value="$n"<mt:if name="item_group_id" eq="$n"> checked="checked"</mt:if> /><label for="$n">$label</label>
HTML
                $innerHTML .= $html;
            }
            return $innerHTML;
        },
        label => 'ItemGroupID',
    },
    stock => {
        html => <<'HTML',
<input type="radio" id="in" name="item_stock" value="1"<mt:if name="item_stock" eq="1"> checked="checked"</mt:if> /><label for="in"> <__trans_section component="SkeletonCartConnector"><__trans phrase="In stock"></__trans_section> </label>
<input type="radio" id="out" name="item_stock" value="0"<mt:unless name="item_stock"> checked="checked"</mt:unless> /><label for="out"> <__trans_section component="SkeletonCartConnector"><__trans phrase="Out of stock"></__trans_section></label>
HTML
        label => 'ItemSTOCK',
    },
    stock_message => {
        html => <<'HTML',
<input type="text" name="item_stock_message" id="item_stock_message" class="full-width full" value="<mt:if name="item_stock_message"><mt:var name="item_stock_message" escape="html"><mt:else><__trans_section component="SkeletonCartConnector"><__trans phrase="We are not in stock now."></__trans_section></mt:if>" mt:watch-change="1" autocomplete="off" /><br />
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="When you chose a stockout, this message is displayed in substitution for a order button."></__trans_section></span>
HTML
        label => 'A message during absence of goods. (ex)Arrival Information.',
    },
    quantity => {
        html => <<'HTML',
<input type="text" class="short full" name="item_stock_quantity" id="item_stock_quantity" value="<mt:var name="item_stock_quantity" escape="html">" mt:watch-change="1" autocomplete="off" /><br />
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="Quantity of Item."></__trans_section></span>
HTML
        label => 'ItemStockQuantity',
        condition => sub {
            stock_enabled();
        },
    },
    weight => {
        html => <<'HTML',
<input type="text" class="short full" name="item_weight" id="item_weight" value="<mt:var name="item_weight" escape="html">" mt:watch-change="1" autocomplete="off" /><br />
<span class="hint"><__trans_section component="SkeletonCartConnector"><__trans phrase="Enter item's weight."></__trans_section></span>
HTML
        label => 'ItemWeight',
        condition => sub {
            use_item_weight();
        },
    },
);

sub _insert_element {
    my ($tmpl, $target, $id, $label, $innerHTML, $position, $field_loop, $prefs) = @_;
    my $plugin = MT->component('SkeletonCartConnector');
    $label = $plugin->translate($label);
    if(USE_SORTABLE_FIELD && (is_mt51() || is_mt52() || is_mt6())) {
        push @$field_loop, {
            field_html => $innerHTML,
            field_id => $id,
            field_name => $id,
            show_field => 1,
            field_label => $label,
            label_class => 'top-label',
        };
        push @$prefs, $id unless grep { $_ eq $id } @$prefs;
    }
    else {
        my $host_node = $tmpl->getElementById($target);
        my $block_node = $tmpl->createElement(
            'app:setting', {
                id => $id,
                label => $label,
                label_class => 'top-label',
            }
        );
        $block_node->innerHTML($innerHTML);
        if ($position eq 'after') {
            $tmpl->insertAfter($block_node, $host_node);
        } elsif ($position eq 'before') {
            $tmpl->insertBefore($block_node, $host_node);
        }
    }
}

sub _log {
    my ($param) = @_;
    require Data::Dumper;
    open my $f, ">>skeltoncart.log"
        or return;
    my $time = MT::Util::epoch2ts(undef, time) . ':';
    print $f $time;
    print $f Data::Dumper->Dump([$param]), "\n";
    close $f;
    return;
}

sub _code_to_value {
    my ($code, @args) = @_;
    my $value = $code;
    if(ref $code && ref $code eq 'CODE') {
        $value = $code->(@args);
    }
    return $value;
}

sub param_edit_entry {
    my ($eh, $app, $param, $tmpl) = @_;
    return unless enabled();
    return unless UNIVERSAL::isa($tmpl, 'MT::Template');

    my $plugin = MT->component('SkeletonCartConnector');
    my $field_loop = $param->{field_loop} || [];
    my $prefs = $app->permissions->entry_prefs;
    my @prefs = split ",", $prefs;
    my $last_item = 'text';

    foreach my $item_name (@ITEMS) {
        my $item = $ITEMS{$item_name} or next;
        next if $item->{condition} && !$item->{condition}->();
        my $html = _code_to_value($item->{html}, $plugin, $app, $param, $tmpl);
        my $label = $plugin->translate(
            _code_to_value($item->{label}, $plugin, $app, $param, $tmpl));
        _insert_element($tmpl, $last_item, 'item_'.$item_name,
                        $label, $html, 'after', $field_loop, \@prefs);
        $last_item = 'item_'.$item_name;
    }

    if(USE_SORTABLE_FIELD && (is_mt51() || is_mt52() || is_mt6())) {
        my $i = 0;
        my %prefs = map { $_ => $i++ } @prefs;
        $field_loop = [ sort {
            $prefs{$a->{field_name}} <=> $prefs{$b->{field_name}}
        } @$field_loop ];
        $param->{field_loop} = $field_loop;
    }

    return 1;
}

sub source_list_entry {
    my ($cb, $app, $tmpl_ref) = @_;
    return 1 if is_mt5_or_later();
    my $old = quotemeta(<<'HTML');
<$mt:include name="include/header.tmpl"$>
HTML
    my $new = <<HTML;
<mt:setvarblock name="html_head" append="1">
<style type="text/css">
.entry-listing-table .stock {
  white-space: nowrap;
  width: 1%;
}
</style>
</mt:setvarblock>

HTML
    $$tmpl_ref =~ s!($old)!$new$1!;
    return 1;
}

sub source_entry_table {
    return 1 unless stock_enabled();
    if(is_mt42() || is_mt43()) {
        source_entry_table_mt42(@_);
    }
    elsif(is_mt5_or_later()) {
        source_entry_table_mt5(@_);
    }
    return 1;
}

sub source_entry_table_mt42 {
    my ($cb, $app, $tmpl_ref) = @_;
    # thead
    my $old = quotemeta(<<'HTML');
                <th class="title"><__trans phrase="Title"></th>
HTML
    my $new = <<HTML;
                <th class="stock"><__trans_section component="SkeletonCartConnector"><__trans phrase="ItemStockQuantity"></__trans_section></th>
HTML
    $$tmpl_ref =~ s!($old)!$1$new!;
    # tbody
    $old = quotemeta(<<'HTML');
                <$mt:var name="title" escape="html"$>
            </mt:if>
        </mt:if>
                </td>
HTML
    $new = <<HTML;
<td class="stock">
  <mt:if name="has_edit_access">
    <mt:if name="is_power_edit">
      <input type="text" name="item_stock_quantity_<mt:var name="id"/>" value="<mt:var name="item_stock_quantity" escape="html" default="0" />" size="6" />
    <mt:else>
      <mt:var name="item_stock_quantity" escape="html" default="0" />
    </mt:if>
  <mt:else>
    <mt:var name="item_stock_quantity" escape="html" default="0" />
  </mt:if>
</td>
HTML
    $$tmpl_ref =~ s!($old)!$1$new!;
    return 1;
}

sub source_entry_table_mt5 {
    my ($cb, $app, $tmpl_ref) = @_;
    # thead
    my $old = quotemeta(<<'HTML');
                <th class="blog"><__trans phrase="Website/Blog"></th>
                </mt:if>
            </mt:unless>
        </mt:unless>
HTML
    my $new = <<HTML;
                <th class="stock"><__trans_section component="SkeletonCartConnector"><__trans phrase="ItemStockQuantity"></__trans_section></th>
HTML
    $$tmpl_ref =~ s!($old)!$1$new!;
    # tbody
    $old = quotemeta(<<'HTML');
                <$mt:var name="title" escape="html" default="..."$>
            </mt:if>
        </mt:if>
                </td>
HTML
    $new = <<HTML;
<td class="stock">
  <mt:if name="has_edit_access">
    <mt:if name="is_power_edit">
      <input type="text" name="item_stock_quantity_<mt:var name="id"/>" value="<mt:var name="item_stock_quantity" escape="html" default="0" />" size="6" />
    <mt:else>
      <mt:var name="item_stock_quantity" escape="html" default="0" />
    </mt:if>
  <mt:else>
    <mt:var name="item_stock_quantity" escape="html" default="0" />
  </mt:if>
</td>
HTML
    $$tmpl_ref =~ s!($old)!$1$new!;
    return 1;
}

sub _normalize_number {
    my ($number) = @_;
    require Encode;
    require MT::I18N;
    my $enc = MT::I18N::guess_encoding($number);
    $number = Encode::decode($enc, $number)
        unless Encode::is_utf8($number);
    $number =~ tr/\x{ff10}-\x{ff19}\x{ff0c}\x{ff0e}\x{2212}/0-9,.\-/;
    $number =~ s/,//g;
    return $number;
}

sub pre_save_entry {
    my ($cb, $app, $entry, $org_entry) = @_;
    return 1 unless enabled() && (stock_enabled() || use_item_weight());
    my $id = $entry->id or return 1;
    my $perms = $app->permissions;
    my $user = $app->user;
        return 1 unless $perms->can_edit_entry($entry, $user, 1);
    my $plugin = MT->component('SkeletonCartConnector');

    # check quantity
    if(stock_enabled()) {
        my $quantity;
        if ($app->mode eq 'save_entries') {
            $quantity = _normalize_number($app->param('item_stock_quantity_'.$id)) || 0;
        } else {
            $quantity = _normalize_number($app->param('item_stock_quantity')) || 0;
        }
        return $cb->error(
            $plugin->translate('Stock Quantity must be a number.')
        ) unless $quantity =~ m!^[0-9]+$!;
        $entry->item_stock_quantity($quantity);
    }

    if($app->mode ne 'save_entries') {
        # check price
        my $price = _normalize_number($app->param('item_price'));
        return $cb->error(
            $plugin->translate('Price must be a number.')
        ) unless $price =~ m!^\-?[0-9]+$!;
        $entry->item_price($price);

        # check weight
        if(use_item_weight()) {
            my $weight = _normalize_number($app->param('item_weight'));
            if(defined $weight && length $weight > 0) {
                # require Encode;
                # require MT::I18N;
                # my $enc = MT::I18N::guess_encoding($weight);
                # $weight = Encode::decode($enc, $weight)
                #     unless Encode::is_utf8($weight);
                # $weight =~ tr/\x{ff10}-\x{ff19}\x{ff0c}\x{ff0e}\x{2212}/0-9,.\-/;
                # $weight =~ s/,//g;
                require Scalar::Util;
                if (!Scalar::Util::looks_like_number($weight) || $weight < 0) {
                    return $cb->error(
                        $plugin->translate('Item weight must be a positive number.')
                    );
                }
            }
            $entry->item_weight($weight);
        }
    }

    return 1;
}

sub source_edit_entry_batch {
    my ($cb, $app, $tmpl_ref) = @_;
    # th
    my $old = quotemeta(<<'HTML');
    <th class="col head title primary"><span class="col-label"><__trans phrase="Title"></span></th>
HTML
    my $new = <<HTML;
    <th class="col head stock"><span class='col-label"><__trans_section component="SkeletonCartConnector"><__trans phrase="ItemStockQuantity"></__trans_section></span></th>
HTML
    $$tmpl_ref =~ s!($old)!$1$new!;
    # td
    $old = quotemeta(<<'HTML');
        <mt:var name="title" escape="html" default="...">
      </mt:if>
      </td>
HTML
    $new = <<HTML;
      <td class="col stock">
      <mt:if name="has_edit_access">
        <input type="text" name="item_stock_quantity_<mt:var name="id"/>" class="text full" value="<mt:var name="item_stock_quantity" escape="html" default="0" />" />
      <mt:else>
        <mt:var name="item_stock_quantity" escape="html" default="0" />
      </mt:if>
      </td>
HTML
    $$tmpl_ref =~ s!($old)!$1$new!;
    return 1;
}

sub cb_init_request {
    my ($cb, $app) = @_;
    return 1 unless (is_mt51() || is_mt52() || is_mt6()) && enabled() && stock_enabled();
    my $plugin = MT->component('SkeletonCartConnector');
    $plugin->registry(
        list_properties => entry => item_stock_quantity => {
            base => '__virtual.integer',
            col => 'item_stock_quantity',
            label => $plugin->translate('ItemStockQuantity'),
            display => 'force',
            order => 210,
            html => sub {
                my $prop = shift;
                my ($obj, $app, $opts) = @_;
                return '' unless $obj->can('item_stock_quantity');
                my $qty = $obj->item_stock_quantity;
                return defined $qty ? $qty : '';
            }
        },
    );
    return 1;
}

sub cb_build_page {
    my ($cb, %args) = @_;
    my $map = $args{template_map}
        or return 1;
    require MT::PublishOption;
    return 1 unless ($map->build_type);
    return 1 if ($map->build_type == MT::PublishOption::DYNAMIC());
    return 1 unless (enabled() && stock_enabled() && use_dynamic_block());

    my $ctx = $args{context};
    my $entry_ids = $ctx->stash('skeletoncart_entry_ids') || []; 
    return 1 unless $entry_ids && @$entry_ids;

    my $app = MT->instance;
    my $cgi_server_path = $app->server_path() || '';
    $cgi_server_path =~ s!/*$!!;
    my $mt_php_path = File::Spec->canonpath("$cgi_server_path/php/mt.php");
    my $mt_util_path = File::Spec->canonpath("$cgi_server_path/php/lib/MTUtil.php");
    my $blog = $args{blog};
    my $blog_id = $blog->id;
    my $config_file = $app->{cfg_file};
    my $entry_ids_str = join ',', @$entry_ids; 
    my $create_instance = '';
    if(is_mt5_or_later()) {
        $create_instance = "\$mt = MT::get_instance($blog_id, '$config_file');";
    }
    else {
        $create_instance = "\$mt = new MT($blog_id, '$config_file');";
    }

    my $prefix = <<HTML;
<?php
include('$mt_php_path');
require_once('$mt_util_path');
$create_instance
\$mt->init_plugins();
\$ctx = \$mt->context();
\$entry_ids = array($entry_ids_str);
\$item_stock_quantity = skeletoncartconnector_get_item_real_stock_quantity(\$ctx, $blog_id, \$entry_ids);
?>
HTML

    my $content = $args{content};
    if($content && $$content) {
        $$content = $prefix . $$content;
    }
    return 1;
}

1;
__END__
