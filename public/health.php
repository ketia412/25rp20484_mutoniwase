<?php
// DO NOT put any blank lines or spaces before this line!
require_once __DIR__ . '/../config/json_storage.php';
require_once __DIR__ . '/../config/db.php';
// Helper function for JSON storage compatibility
if (!function_exists('getJsonData')) {
    function getJsonData() {
        return JsonStorage::readFeedback();
    }
}

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

$health = [
    'status' => 'healthy',
    'timestamp' => date('Y-m-d H:i:s'),
    'service' => '25rp20484_mutoniwase-feedback-app',
    'version' => 'v1.0',
    'checks' => []
];

// Check 1: JSON Storage Health
try {
    require_once __DIR__ . '/../config/json_storage.php';
    require_once __DIR__ . '/../config/db.php';
    $data = getJsonData();
    if (is_array($data)) {
        $health['checks']['json_storage'] = [
            'status' => 'accessible',
            'message' => 'JSON storage is accessible and readable.'
        ];
    } else {
        throw new Exception('JSON data is not an array.');
    }
} catch (Exception $e) {
    $health['checks']['json_storage'] = [
        'status' => 'failed',
        'message' => 'JSON storage error: ' . $e->getMessage()
    ];
    $health['status'] = 'unhealthy';
}

// Check 2: Disk Space
$diskFree = disk_free_space('/');
$diskTotal = disk_total_space('/');
$diskUsagePercent = round((1 - $diskFree / $diskTotal) * 100, 2);

$health['checks']['disk_space'] = [
    'status' => $diskUsagePercent < 90 ? 'ok' : 'warning',
    'usage_percent' => $diskUsagePercent,
    'free_gb' => round($diskFree / 1024 / 1024 / 1024, 2),
    'total_gb' => round($diskTotal / 1024 / 1024 / 1024, 2)
];

if ($diskUsagePercent >= 90) {
    $health['status'] = 'degraded';
}

// Check 3: Memory Usage
$memoryUsage = memory_get_usage(true);
$memoryLimit = ini_get('memory_limit');
$memoryLimitBytes = convertToBytes($memoryLimit);
$memoryUsagePercent = round(($memoryUsage / $memoryLimitBytes) * 100, 2);

$health['checks']['memory'] = [
    'status' => $memoryUsagePercent < 80 ? 'ok' : 'warning',
    'usage_percent' => $memoryUsagePercent,
    'used_mb' => round($memoryUsage / 1024 / 1024, 2),
    'limit' => $memoryLimit
];

// Check 4: Required Files
$requiredFiles = [
    __DIR__ . '/../config/db.php',
    __DIR__ . '/index.php',
    __DIR__ . '/api/submit.php'
];

$fileCheckPassed = true;
foreach ($requiredFiles as $file) {
    if (!file_exists($file)) {
        $fileCheckPassed = false;
        break;
    }
}

$health['checks']['files'] = [
    'status' => $fileCheckPassed ? 'ok' : 'failed',
    'message' => $fileCheckPassed ? 'All required files present' : 'Missing required files'
];

if (!$fileCheckPassed) {
    $health['status'] = 'unhealthy';
}

$health['checks']['php_version'] = [
    'status' => 'ok',
    'version' => phpversion(),
    'required' => '>=7.4'
];

// Set HTTP status code based on health
if ($health['status'] === 'unhealthy') {
    http_response_code(503); // Service Unavailable
} elseif ($health['status'] === 'degraded') {
    http_response_code(200); // OK but with warnings
} else {
    http_response_code(200); // OK
}

// Output health check result
echo json_encode($health, JSON_PRETTY_PRINT);

/**
 * Convert memory limit string to bytes
 */
function convertToBytes($value) {
// Check 1: JSON Storage Health
    $unit = strtolower(substr($value, -1));
    $value = (int)$value;
    
    switch($unit) {
        case 'g':
            $value *= 1024;
        case 'm':
            $value *= 1024;
        case 'k':
            $value *= 1024;
    }
    
    return $value;
}
?>