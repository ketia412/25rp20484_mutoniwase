<?php require_once '../../config/db.php'; ?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - 25rp20484-mutoniwase</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <div class="container mx-auto px-4 py-8">
        <h1 class="text-4xl font-bold text-center text-green-600 mb-8">Admin Dashboard</h1>
        
        <?php
        $total = $pdo->query("SELECT COUNT(*) FROM feedback")->fetchColumn();
        $pending = $pdo->query("SELECT COUNT(*) FROM feedback WHERE status='pending'")->fetchColumn();
        $approved = $pdo->query("SELECT COUNT(*) FROM feedback WHERE status='approved'")->fetchColumn();
        ?>
        
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
            <div class="bg-white rounded-lg shadow p-6 text-center">
                <h3 class="text-gray-600 text-lg mb-2">Total Feedback</h3>
                <p class="text-4xl font-bold text-blue-600"><?= $total ?></p>
            </div>
            <div class="bg-white rounded-lg shadow p-6 text-center">
                <h3 class="text-gray-600 text-lg mb-2">Pending</h3>
                <p class="text-4xl font-bold text-yellow-600"><?= $pending ?></p>
            </div>
            <div class="bg-white rounded-lg shadow p-6 text-center">
                <h3 class="text-gray-600 text-lg mb-2">Approved</h3>
                <p class="text-4xl font-bold text-green-600"><?= $approved ?></p>
            </div>
        </div>

        <div class="text-center">
            <a href="manage.php" class="bg-green-600 text-white px-6 py-3 rounded-lg hover:bg-green-700">
                Manage Feedback
            </a>
            <a href="../index.php" class="bg-gray-600 text-white px-6 py-3 rounded-lg hover:bg-gray-700 ml-4">
                Back to Home
            </a>
        </div>
    </div>
</body>
</html>