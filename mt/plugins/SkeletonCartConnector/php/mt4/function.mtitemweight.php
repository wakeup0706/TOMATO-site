<?php
function smarty_function_mtitemweight($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $weight = $entry['entry_item_weight'];
    if (empty($weight)) {
        $weight = 0;
    }
    return $weight;
}
?>
