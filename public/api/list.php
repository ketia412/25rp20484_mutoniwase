<?php
header('Content-Type: application/json');
require_once __DIR__ . '/../../config/db.php';

try {
    $db = getDbConnection();
    $allFeedback = $db['getAllFeedback']();
    
    // Filter for approved feedback only
    $approvedFeedback = array_filter($allFeedback, function($item) {
        return ($item['status'] ?? '') === 'approved';
    });
    
    // Reset array keys
    $approvedFeedback = array_values($approvedFeedback);
    
    echo json_encode([
        'success' => true,
        'data' => $approvedFeedback
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Error: ' . $e->getMessage()
    ]);
}
?>