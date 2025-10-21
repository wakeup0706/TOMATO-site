<?php
function smarty_function_mtitemstock($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $stock = $entry['entry_item_stock'];
    if (empty($stock)) {
        $stock = 0;
    }
    return $stock;
}
?>
