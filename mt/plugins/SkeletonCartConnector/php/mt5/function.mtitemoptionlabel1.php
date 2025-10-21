<?php
function smarty_function_mtitemoptionlabel1($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $option_label_1 = skeletoncartconnector_get_plugin_config_value($ctx, 'item_option_label_1');
    if (empty($option_label_1)) {
        $option_label_1 = '';
    }
    return $option_label_1;
}
?>
