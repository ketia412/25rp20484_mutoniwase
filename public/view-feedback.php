<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Feedback - 25rp20484-mutoniwase</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <div class="container mx-auto px-4 py-8">
        <div class="max-w-4xl mx-auto">
            <h1 class="text-4xl font-bold text-center text-blue-600 mb-8">All Feedback</h1>
            <a href="index.php" class="text-blue-600 hover:underline mb-4 inline-block">← Back to Form</a>
            
            <div id="feedbackList" class="space-y-4"></div>
        </div>
    </div>

    <script>
        async function loadFeedback() {
            const container = document.getElementById('feedbackList');
            try {
                const response = await fetch('api/list.php');
                const text = await response.text();
                const result = JSON.parse(text);
                
                if (result.success && result.data.length > 0) {
                    container.innerHTML = result.data.map(item => `
                        <div class="bg-white rounded-lg shadow p-6">
                            <div class="flex justify-between items-start mb-2">
                                <h3 class="font-semibold text-lg">${item.name}</h3>
                                <span class="text-yellow-500">${'⭐'.repeat(item.rating)}</span>
                            </div>
                            <p class="text-gray-600 text-sm mb-2">${item.email}</p>
                            <p class="text-gray-800">${item.message}</p>
                            <p class="text-gray-500 text-sm mt-2">${new Date(item.created_at).toLocaleString()}</p>
                        </div>
                    `).join('');
                } else {
                    container.innerHTML = '<p class="text-center text-gray-500">No feedback yet</p>';
                }
            } catch (e) {
                container.innerHTML = '<div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded">Failed to load feedback: ' + e.message + '</div>';
            }
        }
        
        loadFeedback();
    </script>
</body>
</html>