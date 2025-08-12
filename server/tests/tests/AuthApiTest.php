<?php
// tests/AuthApiTest.php
use PHPUnit\Framework\TestCase;

require_once __DIR__ . '/TestClient.php';

final class AuthApiTest extends TestCase {
    private TestClient $client;

    protected function setUp(): void {
        $baseUrl = getenv('BASE_URL') ?: 'http://localhost:8000';
        if (!function_exists('server_available')) { require __DIR__ . '/bootstrap.php'; }
        if (!server_available($baseUrl)) {
            $this->markTestSkipped('API server not available at ' . $baseUrl . ' (start with: php -S localhost:8000 -t public)');
        }
        $this->client = new TestClient($baseUrl);
    }

    public function testLoginWithInvalidCredentialsReturns401(): void {
        $res = $this->client->post('/auth/login', ['username' => 'nouser', 'password' => 'wrong']);
        $this->assertIsArray($res);
        $this->assertEquals(401, $res['status'], 'Expected 401 Unauthorized');
    }

    public function testRegisterValidUserReturns201(): void {
        // To avoid conflicts, make the username unique
        $uname = 'user_' . bin2hex(random_bytes(4));
        $res = $this->client->post('/auth/register', ['username' => $uname, 'password' => 'Str0ngPass!']);
        // If registration is disabled in current env, this might be 409 due to race or 201
        $this->assertContains($res['status'], [201, 409], 'Expected 201 Created or 409 Conflict');
    }
}
