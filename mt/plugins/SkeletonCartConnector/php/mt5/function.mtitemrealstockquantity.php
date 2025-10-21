<?php
function smarty_function_mtitemrealstockquantity($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $stock_quantity = $entry->entry_item_stock_quantity;
    if (empty($stock_quantity)) {
        $stock_quantity = 0;
    }
    return $stock_quantity;
}   
?>
