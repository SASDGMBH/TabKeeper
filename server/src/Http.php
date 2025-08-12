<?php
namespace TabKeeper;

class Http {
    public static function json($data, int $code=200): void {
        http_response_code($code);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        exit;
    }

    public static function bearerUser(): ?array {
        $hdr = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
        if (!preg_match('/Bearer\s+(\S+)/', $hdr, $m)) return null;
        $token = $m[1];
        $stmt = Database::pdo()->prepare('SELECT id,email FROM users WHERE api_token=?');
        $stmt->execute([$token]);
        $user = $stmt->fetch();
        return $user ?: null;
    }

    public static function body(): array {
        $raw = file_get_contents('php://input');
        $in = json_decode($raw, true);
        return is_array($in) ? $in : [];
    }
}
