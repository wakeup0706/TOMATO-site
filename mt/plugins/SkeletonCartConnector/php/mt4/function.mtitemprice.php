<?php
function smarty_function_mtitemprice($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $price = $entry['entry_item_price'];
    if (empty($price)) {
        $price = '';
    }
    return $price;
}
?>
