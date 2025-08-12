<?php
namespace TabKeeper;

class Router {
    private array $routes = [];

    public function add(string $method, string $pattern, callable $handler): void {
        $regex = '#^' . preg_replace('#\{(\w+)\}#', '(?P<$1>[^/]+)', $pattern) . '$#';
        $this->routes[] = [$method, $regex, $handler];
    }

    public function run(string $method, string $path) {
        foreach ($this->routes as [$m, $re, $h]) {
            if ($m !== $method) continue;
            if (preg_match($re, $path, $m2)) {
                return $h($m2);
            }
        }
        Http::json(['error'=>'not found'], 404);
    }
}
