<?php
// tests/ProjectsApiTest.php
use PHPUnit\Framework\TestCase;

require_once __DIR__ . '/TestClient.php';

final class ProjectsApiTest extends TestCase {
    private TestClient $client;
    private ?string $token = null;

    protected function setUp(): void {
        $baseUrl = getenv('BASE_URL') ?: 'http://localhost:8000';
        if (!function_exists('server_available')) { require __DIR__ . '/bootstrap.php'; }
        if (!server_available($baseUrl)) {
            $this->markTestSkipped('API server not available at ' . $baseUrl);
        }
        $this->client = new TestClient($baseUrl);
    }

    private function loginOrSkip(): void {
        // Try to login with known testing user; adjust as needed
        $res = $this->client->post('/auth/login', ['username' => 'testuser', 'password' => 'secret']);
        if ($res['status'] !== 200 || empty($res['json']['token'])) {
            $this->markTestSkipped('No testing user available for authenticated tests. Create testuser/secret or adjust credentials.');
        }
        $this->token = $res['json']['token'];
    }

    public function testProjectsWithoutTokenReturns401(): void {
        $res = $this->client->get('/projects');
        $this->assertEquals(401, $res['status'], 'Expected 401 when no token is provided');
    }

    public function testCreateProjectAndListIt(): void {
        $this->loginOrSkip();
        $headers = ['Authorization' => 'Bearer ' . $this->token];
        $title = 'Demo Projekt ' . bin2hex(random_bytes(3));
        $create = $this->client->post('/projects', ['title' => $title, 'description' => 'Test'], $headers);
        $this->assertEquals(201, $create['status'], 'Project creation should return 201');
        $this->assertArrayHasKey('json', $create);
        $this->assertNotEmpty($create['json']['project_id'] ?? null);

        $list = $this->client->get('/projects', $headers);
        $this->assertEquals(200, $list['status']);
        $found = false;
        foreach ($list['json']['data'] ?? [] as $p) {
            if (($p['title'] ?? '') === $title) { $found = True; break; }
        }
        $this->assertTrue($found, 'Created project should appear in list');
    }
}
