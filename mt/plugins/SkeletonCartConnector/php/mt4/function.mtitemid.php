<?php
function smarty_function_mtitemid($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $use_entry_id = skeletoncartconnector_get_plugin_config_value($ctx, 'use_entry_id');
    $item_id = $use_entry_id ? $entry['entry_id'] : $entry['entry_item_id'];
    if (empty($item_id)) {
        $item_id = '';
    }
    return $item_id;    
}
?>
