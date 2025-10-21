<?php
function smarty_function_mtitemoptionfield1($args, &$ctx) {
    $str = skeletoncartconnector_make_option_field($ctx, 1);
    return $str;
}
?>
