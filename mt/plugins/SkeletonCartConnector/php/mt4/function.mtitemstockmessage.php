<?php
function smarty_function_mtitemstockmessage($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $stock_message = $entry['entry_item_stock_message'];
    if (empty($stock_message)) {
        $stock_message = '';
    }
    return $stock_message;
}
?>
