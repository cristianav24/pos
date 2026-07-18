<?php
// Router for PHP built-in server to emulate Apache + CodeIgniter .htaccess.
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

// Serve existing static files (css/js/images/etc.) directly with correct MIME.
$file = __DIR__ . $path;
if ($path !== '/' && file_exists($file) && !is_dir($file)) {
    return false;
}

// Normalize server vars so CodeIgniter sees the front controller as the script,
// exactly like Apache does through the .htaccess rewrite. This keeps base_url()
// anchored at the site root regardless of how many segments the URL has.
$_SERVER['SCRIPT_NAME'] = '/index.php';
$_SERVER['SCRIPT_FILENAME'] = __DIR__ . '/index.php';
$_SERVER['PHP_SELF'] = '/index.php';

require __DIR__ . '/index.php';
