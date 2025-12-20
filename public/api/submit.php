<?php
error_reporting(0); // Suppress warnings for clean JSON response
header('Content-Type: application/json');

require_once '../../config/json_storage.php';

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception('Invalid request method');
    }
    
    $name = trim($_POST['name'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $message = trim($_POST['message'] ?? '');
    $rating = (int)($_POST['rating'] ?? 0);
    
    // Validation
    if (empty($name) || empty($email) || empty($message)) {
        throw new Exception('All fields are required');
    }
    
    if ($rating < 1 || $rating > 5) {
        throw new Exception('Rating must be between 1 and 5');
    }
    
    // Save feedback
    $result = JsonStorage::addFeedback($name, $email, $message, $rating);
    
    echo json_encode([
        'success' => true,
        'message' => 'Feedback submitted successfully',
        'data' => $result
    ]);
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => $e->getMessage()
    ]);
}
?>