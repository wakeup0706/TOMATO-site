<?php
function smarty_function_mtitemoptionlabel4($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $option_label_4 = skeletoncartconnector_get_plugin_config_value($ctx, 'item_option_label_4');
    if (empty($option_label_4)) {
        $option_label_4 = '';
    }
    return $option_label_4;
}
?>
