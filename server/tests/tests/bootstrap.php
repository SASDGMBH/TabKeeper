<?php
// tests/bootstrap.php
// Set environment to testing
putenv('APP_ENV=testing');
// Composer autoload (adjust path if needed)
$autoloadPaths = [
    __DIR__ . '/../vendor/autoload.php',   // if tests folder moved under project root
    __DIR__ . '/../../vendor/autoload.php' // if tests/ is sibling of vendor/
];
foreach ($autoloadPaths as $p) {
    if (file_exists($p)) { require $p; break; }
}
// Simple skip helper
function server_available($baseUrl) {
    $parts = parse_url($baseUrl);
    if (!isset($parts['host']) || !isset($parts['port'])) {
        $parts['port'] = ($parts['scheme'] ?? 'http') === 'https' ? 443 : 80;
    }
    $host = $parts['host'];
    $port = $parts['port'];
    $fp = @fsockopen($host, $port, $errno, $errstr, 0.5);
    if ($fp) { fclose($fp); return true; }
    return false;
}
