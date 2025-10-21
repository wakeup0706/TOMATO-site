<?php
function smarty_function_mtitemname($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $name = $entry['entry_item_name'];
    if (empty($name)) {
        $name = '';
    }
    return $name;
}
?>
