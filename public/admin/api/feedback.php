<?php
header('Content-Type: application/json');
require_once '../../../config/db.php';

try {
    $db = getDbConnection();
    $allFeedback = $db['getAllFeedbackForAdmin']();
    
    // Return all feedback (including pending) for admin
    echo json_encode([
        'success' => true,
        'data' => array_values($allFeedback)
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Error: ' . $e->getMessage()
    ]);
}
