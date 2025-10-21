package CategoryHS;
use Encode;
use utf8;


my $plugin = new MT::Plugin({
	name => "CategoryHS",
	l10n_class => "CategoryHS::L10N",
});

MT->add_plugin($plugin);

sub edit_entry {
    my ( $cb, $app, $param, $tmpl ) = @_;
	my $blog_id = $app->blog->id;
	require MT::Category;
	@cat_arr=MT::Category->top_level_categories($blog_id);

	my $plugin = MT->component('CategoryHS');
	my $css_top;
	my $toplevel = $plugin->get_config_value('category_toplevel_desabled', 'blog:' . $blog_id);
	if($toplevel){
		foreach (@cat_arr){
			$css_top.='input[name="add_category_id_'.$_->id.'"] { display: none; }';	
		}
	}

if($plugin->get_config_value('category_enabled', 'blog:' . $blog_id)){
$param->{'html_head'} ||= '';
$param->{'html_head'} .= <<__EOH__;
<style type="text/css">
$css_top
</style>
__EOH__
}
}



sub list_category {
    my ( $cb, $app, $param, $tmpl ) = @_;
	my $blog_id = $app->blog->id;

	require MT::Category;

	#category#

	my @ids = map($_->id, grep($_->name_disabled, MT::Category->load({
		'blog_id' => $blog_id,
	})));
	my $css1 = join("\n", map({
		'#cat-'.$_.' span.item-ctrl a { display: none; }'
	} @ids));

	my @ids2 = map($_->id, grep($_->plus_disabled, MT::Category->load({
		'blog_id' => $blog_id,
	})));

	my $css2 = join("\n", map({
		'#cat-'.$_.' span.item-ctrl .plus { display: none; }'
	} @ids2));

	my @ids3 = map($_->id, grep($_->dust_disabled, MT::Category->load({
		'blog_id' => $blog_id,
	})));

	my $css3 = join("\n", map({
		'#cat-'.$_.' span.item-ctrl .delete { display: none; }'
	} @ids3));

	my @ids4 = map($_->id, grep($_->kiji_disabled, MT::Category->load({
		'blog_id' => $blog_id,
	})));

	my $css4 = join("\n", map({
		'#cat-'.$_.' span.count { display: none; }'
	} @ids4));

	my @ids5 = map($_->id, grep($_->nolink_disabled, MT::Category->load({
		'blog_id' => $blog_id,
	})));

	my $css5 = join("\n", map({
		'#cat-'.$_.' .item-label a { pointer-events : none; color:#000; text-decoration:none; }'
	} @ids5));

	my $plugin = MT->component('CategoryHS');

	my $count;
	my $level_val = $plugin->get_config_value('category_level_enabled', 'blog:' . $blog_id);

	#system#

	my $css6;
	my $count;
	my $count_val = $plugin->get_config_value('category_kiji_desabled', 'blog:' . $blog_id);
	if($count_val){
		$count=" .count";
		$css6='.lv-'.$level_val.$count.'{ display: none;}';
	}

	my $css7;
	my $link;
	my $link_val = $plugin->get_config_value('category_link_desabled', 'blog:' . $blog_id);
	if($link_val){
		$link=" .item-label a";
		$css7='.lv-'.$level_val.$link.'{ pointer-events : none; color:#000; text-decoration:none; }';
	}


	my $css8;
	my $dust;
	my $dust_val = $plugin->get_config_value('category_dust_desabled', 'blog:' . $blog_id);
	if($dust_val){
		$dust=" span.item-ctrl .delete ";
		$css8='.lv-'.$level_val.$dust.'{ display: none;}';
	}

	my $css9;
	my $plus;
	my $plus_val = $plugin->get_config_value('category_plus_desabled', 'blog:' . $blog_id);
	if($plus_val){
		$plus=" span.item-ctrl .plus ";
		$css9='.lv-'.$level_val.$plus.'{ display: none;}';
	}

	my $css10;
	my $name;
	my $name_val = $plugin->get_config_value('category_name_desabled', 'blog:' . $blog_id);
	if($name_val){
		$name=" span.item-ctrl a";
		$css10='.lv-'.$level_val.$name.'{ display: none;}';
	}

	my $css11;
	my $sort;
	my $sort_val = $plugin->get_config_value('category_sort_desabled', 'blog:' . $blog_id);
	if($sort_val){
		$css11='span.sort-tab{ display: none !important}';
	}

	my $css12;
	my $sort;
	my $select_val = $plugin->get_config_value('category_select_desabled', 'blog:' . $blog_id);
	if($select_val){
		$css12='.sortable-header input{ display: none !important} .sortable-header select{ display: none !important} .sortable-header button{ display: none !important}';
	}

if($plugin->get_config_value('category_enabled', 'blog:' . $blog_id)){
$param->{'html_head'} ||= '';
$param->{'html_head'} .= <<__EOH__;
<style type="text/css">
$css1
$css2
$css3
$css4
$css5
$css6
$css7
$css8
$css9
$css10
$css11
$css12
</style>
__EOH__
}

}


sub edit_category {
    my ( $cb, $app, $param, $tmpl ) = @_;



    #######################
    #####name_desabled#####
    #######################

    my $field = $tmpl->createElement('app:setting', {
		id => 'name_disabled',
		label => $app->translate('NameChange_NO'),
	});
    $field->innerHTML(<<__EOH__);
<input type="checkbox" value="1" name="name_disabled" <mt:If name="name_disabled">checked="checked"</mt:If> />
__EOH__

    my $description1 = $tmpl->getElementById('description');
    $tmpl->insertAfter($field, $description1);

    #######################
    ######plus_desabled####
    #######################

    my $field2 = $tmpl->createElement('app:setting', {
		id => 'plus_disabled',
		label => $app->translate('PLUS_NO'),
	});
    $field2->innerHTML(<<__EOH__);
<input type="checkbox" value="1" name="plus_disabled" <mt:If name="plus_disabled">checked="checked"</mt:If> />
__EOH__

    my $description2 = $tmpl->getElementById('description');
    $tmpl->insertAfter($field2, $description2);

    #######################
    ######dust_disabled####
    #######################

    my $field3 = $tmpl->createElement('app:setting', {
		id => 'dust_disabled',
		label => $app->translate('DUSTBOX_NO'),
	});
    $field3->innerHTML(<<__EOH__);
<input type="checkbox" value="1" name="dust_disabled" <mt:If name="dust_disabled">checked="checked"</mt:If> />
__EOH__

    my $description3 = $tmpl->getElementById('description');
    $tmpl->insertAfter($field3, $description3);

    #######################
    ######kiji_disabled####
    #######################

    my $field4 = $tmpl->createElement('app:setting', {
		id => 'kiji_disabled',
		label => $app->translate('COUNT_NO'),
	});
    $field4->innerHTML(<<__EOH__);
<input type="checkbox" value="1" name="kiji_disabled" <mt:If name="kiji_disabled">checked="checked"</mt:If> />
__EOH__

    my $description5 = $tmpl->getElementById('description');
    $tmpl->insertAfter($field4, $description5);

    ###############################
    ########nolink_disabled########
    ###############################

    my $field5 = $tmpl->createElement('app:setting', {
		id => 'nolink_disabled',
		label =>$app->translate('LINK_NO'),
	});
    $field5->innerHTML(<<__EOH__);
<input type="checkbox" value="1" name="nolink_disabled" <mt:If name="nolink_disabled">checked="checked"</mt:If> />
__EOH__

    my $description6 = $tmpl->getElementById('description');
    $tmpl->insertAfter($field5, $description6);


	my $blog_id = $app->blog->id;
	my $plugin = MT->component('CategoryHS');
	my $hide_val = $plugin->get_config_value('hide_category_enabled', 'blog:' . $blog_id);
        my $css_r='';
	if($hide_val){
			$css_r='div#nolink_disabled-field{display:none;} div#nolink_disabled-field{display:none;} div#kiji_disabled-field{display:none;} div#kiji_disabled-field{display:none;} div#dust_disabled-field{display:none;} div#plus_disabled-field{display:none;} div#name_disabled-field{display:none;} body#edit-category fieldset#category-ping{display:none;} body#edit-category #disabled-field{display:none;}';
	}

$param->{'html_head'} ||= '';
$param->{'html_head'} .= <<__EOH__;
<style type="text/css">
$css_r
</style>
__EOH__


}

sub cms_pre_save_category {
    my ( $cb, $app, $category, $original ) = @_;
    $category->name_disabled($app->param('name_disabled') ? 1 : 0);
    $category->plus_disabled($app->param('plus_disabled') ? 1 : 0);
    $category->dust_disabled($app->param('dust_disabled') ? 1 : 0);
    $category->kiji_disabled($app->param('kiji_disabled') ? 1 : 0);
    $category->nolink_disabled($app->param('nolink_disabled') ? 1 : 0);
    1;
}

1;
