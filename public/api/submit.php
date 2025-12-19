<?php
header('Content-Type: application/json');
require_once __DIR__ . '/../../config/db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit;
}

$name = $_POST['name'] ?? '';
$email = $_POST['email'] ?? '';
$message = $_POST['message'] ?? '';
$rating = intval($_POST['rating'] ?? 0);

// Validation
if (empty($name) || empty($email) || empty($message) || $rating < 1 || $rating > 5) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Invalid input']);
    exit;
}

try {
    $db = getDbConnection();
    $feedback = [
        'name' => $name,
        'email' => $email,
        'message' => $message,
        'rating' => $rating,
        'status' => 'pending'
    ];
    
    $db['insertFeedback']($feedback);
    
    echo json_encode(['success' => true, 'message' => 'Feedback submitted successfully']);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Error: ' . $e->getMessage()]);
}
?>