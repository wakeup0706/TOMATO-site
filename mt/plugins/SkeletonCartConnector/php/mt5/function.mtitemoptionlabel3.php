<?php
function smarty_function_mtitemoptionlabel3($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $option_label_3 = skeletoncartconnector_get_plugin_config_value($ctx, 'item_option_label_3');
    if (empty($option_label_3)) {
        $option_label_3 = '';
    }
    return $option_label_3;
}
?>
