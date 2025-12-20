<?php
// Readiness check for K8s
require_once '../config/db.php';
header('Content-Type: application/json');

try {
    $pdo = getDBConnection();
    echo json_encode(['ready' => true]);
} catch (Exception $e) {
    http_response_code(503);
    echo json_encode(['ready' => false, 'error' => 'Database not ready']);
}
?>