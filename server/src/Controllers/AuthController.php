<?php
namespace TabKeeper\Controllers;

use TabKeeper\Database;
use TabKeeper\Http;

class AuthController {
    private static function mintToken(): string { return bin2hex(random_bytes(32)); }

    public static function register(): void {
        $in = Http::body();
        if (empty($in['email']) || empty($in['password'])) {
            Http::json(['error'=>'email/password required'], 400);
        }
        $hash = password_hash($in['password'], PASSWORD_DEFAULT);
        $stm = Database::pdo()->prepare('INSERT INTO users(email,password_hash) VALUES(?,?)');
        try {
            $stm->execute([$in['email'], $hash]);
        } catch (\PDOException $e) {
            Http::json(['error'=>'email exists'], 409);
        }
        Http::json(['ok'=>true], 201);
    }

    public static function login(): void {
        $in = Http::body();
        $stm = Database::pdo()->prepare('SELECT id,password_hash FROM users WHERE email=?');
        $stm->execute([$in['email'] ?? '']);
        $u = $stm->fetch();
        if (!$u || !password_verify($in['password'] ?? '', $u['password_hash'])) {
            Http::json(['error'=>'invalid creds'], 401);
        }
        $token = self::mintToken();
        Database::pdo()->prepare('UPDATE users SET api_token=? WHERE id=?')->execute([$token, $u['id']]);
        Http::json(['token'=>$token]);
    }
}
