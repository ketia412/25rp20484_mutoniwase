<?php
// Database configuration for 25rp20484-mutoniwase (JSON-based)
require_once __DIR__ . '/json_storage.php';

function getDbConnection() {
    return [
        'getAllFeedback' => function() {
            $data = getJsonData();
            return $data['data'] ?? [];
        },
        'insertFeedback' => function($feedback) {
            $data = getJsonData();
            $feedback['id'] = uniqid();
            $feedback['created_at'] = date('Y-m-d H:i:s');
            $data['data'][] = $feedback;
            saveJsonData($data);
            return $feedback;
        },
        'getAllFeedbackForAdmin' => function() {
            $data = getJsonData();
            return $data['data'] ?? [];
        },
        'updateFeedbackStatus' => function($id, $status) {
            $data = getJsonData();
            foreach ($data['data'] as &$item) {
                if (($item['id'] ?? '') === $id) {
                    $item['status'] = $status;
                    saveJsonData($data);
                    return true;
                }
            }
            return false;
        }
    ];
}
?>