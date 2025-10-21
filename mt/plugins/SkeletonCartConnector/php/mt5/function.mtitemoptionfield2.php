<?php
function smarty_function_mtitemoptionfield2($args, &$ctx) {
    $str = skeletoncartconnector_make_option_field($ctx, 2);
    return $str;
}
?>
