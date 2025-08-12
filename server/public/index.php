<?php
require_once __DIR__ . '/../src/Config.php';
require_once __DIR__ . '/../src/Database.php';
require_once __DIR__ . '/../src/Http.php';
require_once __DIR__ . '/../src/Router.php';
require_once __DIR__ . '/../src/Controllers/AuthController.php';
require_once __DIR__ . '/../src/Controllers/ProjectsController.php';
require_once __DIR__ . '/../src/Controllers/LinksController.php';

use TabKeeper\Router;
use TabKeeper\Http;
use TabKeeper\Controllers\AuthController;
use TabKeeper\Controllers\ProjectsController;
use TabKeeper\Controllers\LinksController;

// Basic CORS (tighten later)
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Authorization, Content-Type');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }

$method = $_SERVER['REQUEST_METHOD'];
$path = strtok($_SERVER['REQUEST_URI'], '?');
$path = preg_replace('#^/+#','/',$path);

$router = new Router();
$router->add('POST','/auth/register', fn()=>AuthController::register());
$router->add('POST','/auth/login',    fn()=>AuthController::login());
$router->add('GET', '/projects',      fn()=>ProjectsController::list());
$router->add('POST','/projects',      fn()=>ProjectsController::create());
$router->add('GET', '/projects/{id}/links', function($m){ return LinksController::list((int)$m['id']); });
$router->add('POST','/links',         fn()=>LinksController::create());
$router->add('POST','/links/{id}/archive', function($m){ return LinksController::archive((int)$m['id']); });

$router->run($method, $path);
