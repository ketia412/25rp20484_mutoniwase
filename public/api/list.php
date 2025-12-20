<?php
// Ensure no output before headers
if (ob_get_level()) ob_clean();

// Enable error reporting for debugging
error_reporting(E_ALL);
ini_set('display_errors', 0); // Don't show errors to users
ini_set('log_errors', 1);

// Set headers
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-cache, must-revalidate');
header('Access-Control-Allow-Origin: *');

try {
    // Include the JSON storage class
    require_once __DIR__ . '/../../config/json_storage.php';
    
    // Get the feedback
    $feedback = JsonStorage::getApprovedFeedback();
    
    // Ensure we're working with an array
    $feedback = is_array($feedback) ? $feedback : [];
    
    // Send the response
    echo json_encode([
        'success' => true,
        'data' => array_values($feedback),
        'count' => count($feedback)
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    
} catch (Exception $e) {
    // Log the error
    error_log('Error in list.php: ' . $e->getMessage());
    
    // Send error response
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'An error occurred while fetching feedback.',
        'error' => $e->getMessage(),
        'data' => []
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
}

// Ensure no other output
exit;