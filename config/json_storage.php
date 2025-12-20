// Helper function for backward compatibility
if (!function_exists('getJsonData')) {
    function getJsonData() {
        return JsonStorage::readFeedback();
    }
}
<?php
/**
 * JSON Storage for 25rp20484-mutoniwase
 * Handles feedback data with proper permissions
 */

class JsonStorage {
    // Use the correct database directory path
    private static $dataDir = '/var/www/database';
    private static $feedbackFile = 'feedback.json';
    
    /**
     * Get the full file path
     */
    private static function getFilePath() {
        return self::$dataDir . '/' . self::$feedbackFile;
    }
    
    /**
     * Initialize storage
     */
    private static function init() {
        $filePath = self::getFilePath();
        
        // Ensure the directory exists with the right permissions
        if (!is_dir(self::$dataDir)) {
            @mkdir(self::$dataDir, 0777, true);
            @chmod(self::$dataDir, 0777);
        }
        
        // Create the file if it doesn't exist
        if (!file_exists($filePath)) {
            @file_put_contents($filePath, json_encode([]));
            @chmod($filePath, 0666);
        } else {
            // Ensure the file is writable
            @chmod($filePath, 0666);
        }
    }
    
    /**
     * Read all feedback
     */
    public static function readFeedback() {
        self::init();
        $filePath = self::getFilePath();
        
        if (!file_exists($filePath)) {
            return [];
        }
        
        $content = @file_get_contents($filePath);
        if ($content === false) {
            return [];
        }
        
        $data = json_decode($content, true);
        return is_array($data) ? $data : [];
    }
    
    /**
     * Write feedback
     */
    public static function writeFeedback($data) {
        $filePath = self::getFilePath();
        
        // Ensure the directory exists and is writable
        if (!is_dir(self::$dataDir)) {
            if (!@mkdir(self::$dataDir, 0777, true)) {
                error_log("Failed to create directory: " . self::$dataDir);
                throw new Exception("Failed to create directory: " . self::$dataDir);
            }
            @chmod(self::$dataDir, 0777);
        } else {
            // Ensure directory is writable
            if (!is_writable(self::$dataDir)) {
                @chmod(self::$dataDir, 0777);
            }
        }
        
        // Ensure the file is writable
        if (file_exists($filePath) && !is_writable($filePath)) {
            @chmod($filePath, 0666);
        }
        
        // Write the data
        $result = @file_put_contents($filePath, json_encode($data, JSON_PRETTY_PRINT));
        
        if ($result === false) {
            $error = error_get_last();
            error_log("Failed to write to file: " . $filePath . " - " . ($error['message'] ?? 'Unknown error'));
            throw new Exception("Failed to save feedback. Please check server logs for details.");
        }
        
        return true;
    }
    
    /**
     * Add new feedback
     */
    public static function addFeedback($name, $email, $message, $rating) {
        $feedback = self::readFeedback();
        
        $newFeedback = [
            'id' => uniqid('fb_'),
            'name' => htmlspecialchars($name),
            'email' => htmlspecialchars($email),
            'message' => htmlspecialchars($message),
            'rating' => (int)$rating,
            'status' => 'approved',
            'created_at' => date('Y-m-d H:i:s'),
            'student_id' => '25rp20484-mutoniwase'
        ];
        
        $feedback[] = $newFeedback;
        self::writeFeedback($feedback);
        
        return $newFeedback;
    }
    
    /**
     * Get approved feedback
     */
    public static function getApprovedFeedback() {
        $allFeedback = self::readFeedback();
        return array_filter($allFeedback, function($item) {
            return isset($item['status']) && $item['status'] === 'approved';
        });
    }
    
    /**
     * Get statistics
     */
    public static function getStats() {
        $feedback = self::readFeedback();
        $total = count($feedback);
        
        $pending = 0;
        $approved = 0;
        $rejected = 0;
        $totalRating = 0;
        
        foreach ($feedback as $item) {
            $status = $item['status'] ?? 'pending';
            if ($status === 'pending') $pending++;
            if ($status === 'approved') $approved++;
            if ($status === 'rejected') $rejected++;
            $totalRating += $item['rating'] ?? 0;
        }
        
        return [
            'total' => $total,
            'pending' => $pending,
            'approved' => $approved,
            'rejected' => $rejected,
            'average_rating' => $total > 0 ? round($totalRating / $total, 2) : 0
        ];
    }
}
?>