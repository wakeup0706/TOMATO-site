<?php
if (version_compare(VERSION,'5.0.0','>=')) {
      require_once('mt5/function.mtscdir.php');
}
else {
      require_once('mt4/function.mtscdir.php');
}
?>
