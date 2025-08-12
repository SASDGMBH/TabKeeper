<?php
namespace TabKeeper\Controllers;

use TabKeeper\Database;
use TabKeeper\Http;

class ProjectsController {
    public static function list(): void {
        $u = Http::bearerUser(); if (!$u) Http::json(['error'=>'unauthorized'], 401);
        $stm = Database::pdo()->prepare('SELECT id,name,created_at FROM projects WHERE user_id=? ORDER BY created_at DESC');
        $stm->execute([$u['id']]);
        Http::json($stm->fetchAll());
    }

    public static function create(): void {
        $u = Http::bearerUser(); if (!$u) Http::json(['error'=>'unauthorized'], 401);
        $in = Http::body();
        if (empty($in['name'])) Http::json(['error'=>'name required'], 400);
        $stm = Database::pdo()->prepare('INSERT INTO projects(user_id,name) VALUES(?,?)');
        $stm->execute([$u['id'], $in['name']]);
        $id = Database::pdo()->lastInsertId();
        Http::json(['id'=>$id,'name'=>$in['name']], 201);
    }
}
