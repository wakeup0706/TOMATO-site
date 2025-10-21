<?php
function smarty_function_mtitemoptionlabel2($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $option_label_2 = skeletoncartconnector_get_plugin_config_value($ctx, 'item_option_label_2');
    if (empty($option_label_2)) {
        $option_label_2 = '';
    }
    return $option_label_2;
}
?>
