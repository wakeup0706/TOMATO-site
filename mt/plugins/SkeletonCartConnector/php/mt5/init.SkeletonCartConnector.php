<?php
global $mt;
$ctx =& $mt->context();
$ctx->register_prefilter('prefilter_scdynamicblock');
$ctx->register_prefilter('prefilter_ifitemrealstockquantity');

function skeletoncartconnector_get_plugin_config(&$ctx) {
    $blog = $ctx->stash('blog');
    $config = $ctx->mt->db()->fetch_plugin_config('SkeletonCartConnector', 'blog:'.$blog->blog_id);
    return $config;
} 

function skeletoncartconnector_get_plugin_config_value(&$ctx, $key) {
    #$mt = MT::get_instance();
    $blog = $ctx->stash('blog');

    $config = skeletoncartconnector_get_plugin_config($ctx);
    $value = '';
    if (isset($config[$key])) {
       $value = $config[$key]; 
    }
    return $value;
}

function skeletoncartconnector_make_option_field(&$ctx, $n) {
    if(!$n) {
        return '';
    }
    $blog = $ctx->stash('blog');
    $entry = $ctx->stash('entry');
    if(!$entry) {
        return '';
    }

    $config = skeletoncartconnector_get_plugin_config($ctx);
    if(!isset($config['use_item_option_field_'.$n])) {
        return '';
    }

    $method = 'entry_item_option_field_'.$n;
    $str = $entry->$method;
    $str = preg_replace('/,/', '', $str);
    $str = preg_replace('/\r/', '', $str);
    $str = preg_replace('/\n/', ',', $str);
    $list = explode(',', $str);
    if(count($list) == 0) {
        return '';
    }
    $number = $config['item_option_number_'.$n];
    if(!$number) {
        return '';
    }
    $select = '<select name="cart_item_opt' . htmlspecialchars($number) . '">';
    foreach($list as $item) {
        $item = htmlspecialchars($item);
        $select .= '<option value="'.$item.'">'.$item.'</option>'."\n";
    }
    $select .= '</select>';
    return $select;
}

function prefilter_scdynamicblock($tpl_source, &$ctx2) {
    return preg_replace('/<MT:?ScDynamicBlock[^>]*?>.*?<\/MT:?ScDynamicBlock>/is', '', $tpl_source);
} 

function prefilter_ifitemrealstockquantity($tpl_source, &$ctx2) {
    return preg_replace('/<MT:?IfItemRealStockQuantity[^>]*?>.*?<\/MT:?IfItemRealStockQuantity>/is', '', $tpl_source);
}

function skeletoncartconnector_get_item_real_stock_quantity(&$ctx, $blog_id, $entry_ids) {
    $mtdb =& $ctx->mt->db();
    $quantities = array();
    if(empty($entry_ids)) {
        return $quantities;
    }
    $blog = $mtdb->fetch_blog($blog_id);
    $ctx->stash('blog', $blog);
    $ctx->stash('blog_id', $blog_id);
    $entry_ids_str = implode(',', $entry_ids);
    $args = array('not_entry_id' => "0 and entry_id IN ( $entry_ids_str )");
    $entries = $mtdb->fetch_entries($args);
    if(!empty($entries)) {
        foreach($entries as $entry) {
            $quantities[$entry->entry_id] = $entry->entry_item_stock_quantity;
        }
    }
    return $quantities;
}

?>
