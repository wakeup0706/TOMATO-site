<?php
function smarty_function_mtitemoptionlabel5($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $option_label_5 = skeletoncartconnector_get_plugin_config_value($ctx, 'item_option_label_5');
    if (empty($option_label_5)) {
        $option_label_5 = '';
    }
    return $option_label_5;
}
?>
