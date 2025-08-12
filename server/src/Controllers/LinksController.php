<?php
namespace TabKeeper\Controllers;

use TabKeeper\Database;
use TabKeeper\Http;

class LinksController {
    public static function list(int $projectId): void {
        $u = Http::bearerUser(); if (!$u) Http::json(['error'=>'unauthorized'], 401);
        $archived = (isset($_GET['archived']) && $_GET['archived'] === '1') ? '' : ' AND is_archived=0 ';
        $sql = 'SELECT id,title,url,note,is_archived,created_at FROM links WHERE user_id=? AND project_id=? ' . $archived . ' ORDER BY created_at DESC';
        $stm = Database::pdo()->prepare($sql);
        $stm->execute([$u['id'], $projectId]);
        Http::json($stm->fetchAll());
    }

    public static function create(): void {
        $u = Http::bearerUser(); if (!$u) Http::json(['error'=>'unauthorized'], 401);
        $in = Http::body();
        if (empty($in['project_id']) || empty($in['url'])) Http::json(['error'=>'project_id/url required'], 400);
        $stm = Database::pdo()->prepare('INSERT INTO links(user_id,project_id,url,title,note) VALUES(?,?,?,?,?)');
        $stm->execute([$u['id'], $in['project_id'], $in['url'], $in['title'] ?? null, $in['note'] ?? null]);
        $id = Database::pdo()->lastInsertId();
        Http::json(['id'=>$id], 201);
    }

    public static function archive(int $linkId): void {
        $u = Http::bearerUser(); if (!$u) Http::json(['error'=>'unauthorized'], 401);
        $stm = Database::pdo()->prepare('UPDATE links SET is_archived=1 WHERE id=? AND user_id=?');
        $stm->execute([$linkId, $u['id']]);
        Http::json(['ok'=>true]);
    }
}
