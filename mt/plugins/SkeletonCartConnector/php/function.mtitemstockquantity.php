<?php
if (version_compare(VERSION,'5.0.0','>=')) {
      require_once('mt5/function.mtitemstockquantity.php');
}
else {
      require_once('mt4/function.mtitemstockquantity.php');
}
?>
