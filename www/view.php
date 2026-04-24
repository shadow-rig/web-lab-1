<?php
    $file = $_GET['file'];
    if (isset($file)) {
        echo "<pre>";
        include($file);
        echo "</pre>";
    }
?>
