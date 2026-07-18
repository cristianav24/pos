<?php
error_reporting(1);

if (!function_exists('getVersionNumber')) {
    function getVersionNumber() {
        return '10.8';
    }
}

$project = explode('/', $_SERVER['REQUEST_URI'])[1];


$my_info = (object) [
    'version' => getVersionNumber()
];


$update_info = (object) [
    'version' => getVersionNumber()
];

if ($update_info->version > $my_info->version) {
    echo "<h3 class='c_center'>Your version: " . $my_info->version . " Current Version: " . $update_info->version . "<br>";
    echo "<a href='" . base_url('/update/index') . "'>Click to update</a></h3>";
} else {
    echo "<h3 class='c_center'>Running on latest version</h3>";
}
?>