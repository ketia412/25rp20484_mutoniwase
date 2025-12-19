<?php
function getJsonData() {
    $file = __DIR__ . '/../database/feedback.json';
    if (!file_exists($file)) {
        file_put_contents($file, json_encode(['data' => []]));
        return ['data' => []];
    }
    return json_decode(file_get_contents($file), true);
}

function saveJsonData($data) {
    $file = __DIR__ . '/../database/feedback.json';
    return file_put_contents($file, json_encode($data, JSON_PRETTY_PRINT));
}
