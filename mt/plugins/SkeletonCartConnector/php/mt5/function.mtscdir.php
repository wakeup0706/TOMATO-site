<?php
function smarty_function_mtscdir($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $install_dir = skeletoncartconnector_get_plugin_config_value($ctx, 'install_dir');
    if (empty($install_dir)) {
        $install_dir = '';
    }
    return $install_dir;
}
?>
