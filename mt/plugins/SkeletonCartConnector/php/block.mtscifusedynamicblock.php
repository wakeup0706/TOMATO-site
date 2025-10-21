<?php
if (version_compare(VERSION,'5.0.0','>=')) {
    require_once('mt5/block.mtscifusedynamicblock.php');
}
else {
    require_once('mt4/block.mtscifusedynamicblock.php');
}
?>
