<?php
namespace TabKeeper;

class Config {
    private static ?array $env = null;

    public static function env(string $key, $default=null) {
        if (self::$env === null) {
            $path = __DIR__ . '/../.env';
            if (!is_readable($path)) {
                return $default;
            }
            self::$env = parse_ini_file($path);
        }
        return self::$env[$key] ?? $default;
    }
}
