<?php
function smarty_function_mtitemgroupid($args, &$ctx) {
    $entry = $ctx->stash('entry');
    $group_id = $entry['entry_item_group_id'];
    if (empty($group_id)) {
        $group_id = 0;
    }
    return $group_id;
}
?>
