<?php
// tests/TestClient.php
class TestClient {
    private string $baseUrl;
    public function __construct(string $baseUrl) { $this->baseUrl = rtrim($baseUrl, '/'); }
    public function get(string $path, array $headers = []): array {
        return $this->request('GET', $path, null, $headers);
    }
    public function post(string $path, array $body = null, array $headers = []): array {
        return $this->request('POST', $path, $body, $headers);
    }
    private function request(string $method, string $path, ?array $body, array $headers): array {
        $url = $this->baseUrl . $path;
        $ch = curl_init($url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
        $h = ['Content-Type: application/json'];
        foreach ($headers as $k => $v) { $h[] = $k . ': ' . $v; }
        curl_setopt($ch, CURLOPT_HTTPHEADER, $h);
        if ($body !== null) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
        }
        curl_setopt($ch, CURLOPT_HEADER, true);
        curl_setopt($ch, CURLOPT_TIMEOUT, 5);
        $response = curl_exec($ch);
        if ($response === false) {
            $err = curl_error($ch);
            curl_close($ch);
            return ['status' => 0, 'headers' => [], 'json' => null, 'raw' => null, 'error' => $err];
        }
        $status = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $headerSize = curl_getinfo($ch, CURLINFO_HEADER_SIZE);
        $rawHeaders = substr($response, 0, $headerSize);
        $rawBody    = substr($response, $headerSize);
        curl_close($ch);
        $json = json_decode($rawBody, true);
        return ['status' => $status, 'headers' => $rawHeaders, 'json' => $json, 'raw' => $rawBody];
    }
}
