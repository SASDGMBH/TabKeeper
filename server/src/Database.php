<?php
namespace TabKeeper;

use PDO;

class Database {
    private static ?PDO $pdo = null;

    public static function pdo(): PDO {
        if (self::$pdo === null) {
            $dsn = 'mysql:host=' . Config::env('DB_HOST') . ';port=' . Config::env('DB_PORT','3306') . ';dbname=' . Config::env('DB_NAME') . ';charset=utf8mb4';
            self::$pdo = new PDO($dsn, Config::env('DB_USER'), Config::env('DB_PASS'), [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            ]);
        }
        return self::$pdo;
    }
}
