<?php
function logEvent($level, $message, $context = []) {
    $logFile = '/var/log/feedback-app/app.log';
    $timestamp = date('Y-m-d H:i:s');
    $logEntry = sprintf(
        "[%s] [%s] %s %s\n",
        $timestamp,
        strtoupper($level),
        $message,
        json_encode($context)
    );
    file_put_contents($logFile, $logEntry, FILE_APPEND);
}
?>