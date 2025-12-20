<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monitoring Dashboard - 25rp20484_mutoniwase</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="bg-gray-100">
    <div class="container mx-auto px-4 py-8">
        <!-- Header -->
        <div class="bg-gradient-to-r from-blue-600 to-indigo-700 text-white rounded-lg shadow-lg p-6 mb-8">
            <h1 class="text-3xl font-bold">📊 System Monitoring Dashboard</h1>
            <p class="text-blue-100 mt-2">25rp20484_mutoniwase Feedback Management System</p>
            <p class="text-sm text-blue-200 mt-1" id="currentTime"></p>
        </div>

        <!-- System Health Status -->
        <div class="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
            <div class="bg-white rounded-lg shadow p-6">
                <div class="flex items-center justify-between">
                    <div>
                        <p class="text-gray-500 text-sm">System Status</p>
                        <p class="text-2xl font-bold text-green-600" id="systemStatus">Healthy</p>
                    </div>
                    <div class="bg-green-100 p-3 rounded-full">
                        <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                        </svg>
                    </div>
                </div>
            </div>

            <div class="bg-white rounded-lg shadow p-6">
                <div class="flex items-center justify-between">
                    <div>
                        <p class="text-gray-500 text-sm">Database</p>
                        <p class="text-2xl font-bold text-blue-600" id="dbStatus">Connected</p>
                    </div>
                    <div class="bg-blue-100 p-3 rounded-full">
                        <svg class="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 7v10c0 2.21 3.582 4 8 4s8-1.79 8-4V7M4 7c0 2.21 3.582 4 8 4s8-1.79 8-4M4 7c0-2.21 3.582-4 8-4s8 1.79 8 4"></path>
                        </svg>
                    </div>
                </div>
            </div>

            <div class="bg-white rounded-lg shadow p-6">
                <div class="flex items-center justify-between">
                    <div>
                        <p class="text-gray-500 text-sm">Total Feedback</p>
                        <p class="text-2xl font-bold text-purple-600" id="totalFeedback">0</p>
                    </div>
                    <div class="bg-purple-100 p-3 rounded-full">
                        <svg class="w-8 h-8 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 8h10M7 12h4m1 8l-4-4H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-3l-4 4z"></path>
                        </svg>
                    </div>
                </div>
            </div>

            <div class="bg-white rounded-lg shadow p-6">
                <div class="flex items-center justify-between">
                    <div>
                        <p class="text-gray-500 text-sm">Avg Rating</p>
                        <p class="text-2xl font-bold text-yellow-600" id="avgRating">0.0</p>
                    </div>
                    <div class="bg-yellow-100 p-3 rounded-full">
                        <svg class="w-8 h-8 text-yellow-600" fill="currentColor" viewBox="0 0 20 20">
                            <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path>
                        </svg>
                    </div>
                </div>
            </div>
        </div>

        <!-- Charts Row -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
            <div class="bg-white rounded-lg shadow p-6">
                <h3 class="text-lg font-bold text-gray-700 mb-4">Feedback Submissions (Last 7 Days)</h3>
                <canvas id="feedbackChart"></canvas>
            </div>

            <div class="bg-white rounded-lg shadow p-6">
                <h3 class="text-lg font-bold text-gray-700 mb-4">Rating Distribution</h3>
                <canvas id="ratingChart"></canvas>
            </div>
        </div>

        <!-- Recent Activity and Logs -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
            <!-- Recent Feedback -->
            <div class="bg-white rounded-lg shadow p-6">
                <h3 class="text-lg font-bold text-gray-700 mb-4">Recent Feedback</h3>
                <div id="recentFeedback" class="space-y-3 max-h-80 overflow-y-auto">
                    <!-- Populated by JavaScript -->
                </div>
            </div>

            <!-- System Logs -->
            <div class="bg-white rounded-lg shadow p-6">
                <h3 class="text-lg font-bold text-gray-700 mb-4">Recent Logs</h3>
                <div id="systemLogs" class="space-y-2 max-h-80 overflow-y-auto font-mono text-xs">
                    <!-- Populated by JavaScript -->
                </div>
            </div>
        </div>

        <!-- System Metrics -->
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-bold text-gray-700 mb-4">System Metrics</h3>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div>
                    <p class="text-gray-600 mb-2">CPU Usage</p>
                    <div class="w-full bg-gray-200 rounded-full h-4">
                        <div id="cpuBar" class="bg-blue-600 h-4 rounded-full transition-all" style="width: 0%"></div>
                    </div>
                    <p class="text-sm text-gray-500 mt-1"><span id="cpuValue">0</span>%</p>
                </div>

                <div>
                    <p class="text-gray-600 mb-2">Memory Usage</p>
                    <div class="w-full bg-gray-200 rounded-full h-4">
                        <div id="memoryBar" class="bg-purple-600 h-4 rounded-full transition-all" style="width: 0%"></div>
                    </div>
                    <p class="text-sm text-gray-500 mt-1"><span id="memoryValue">0</span>%</p>
                </div>

                <div>
                    <p class="text-gray-600 mb-2">Disk Usage</p>
                    <div class="w-full bg-gray-200 rounded-full h-4">
                        <div id="diskBar" class="bg-green-600 h-4 rounded-full transition-all" style="width: 0%"></div>
                    </div>
                    <p class="text-sm text-gray-500 mt-1"><span id="diskValue">0</span>%</p>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Update current time
        function updateTime() {
            const now = new Date();
            document.getElementById('currentTime').textContent = 
                `Last updated: ${now.toLocaleString()}`;
        }
        updateTime();
        setInterval(updateTime, 1000);

        // Fetch health data
        async function fetchHealthData() {
            try {
                const response = await fetch('/health.php');
                const data = await response.json();
                
                document.getElementById('systemStatus').textContent = data.status;
                document.getElementById('dbStatus').textContent = 
                    data.checks.database?.status === 'connected' ? 'Connected' : 'Disconnected';
                
                // Update system metrics
                if (data.checks.disk_space) {
                    updateProgressBar('disk', data.checks.disk_space.usage_percent);
                }
                if (data.checks.memory) {
                    updateProgressBar('memory', data.checks.memory.usage_percent);
                }
            } catch (error) {
                console.error('Error fetching health data:', error);
            }
        }

        // Fetch feedback statistics
        async function fetchFeedbackStats() {
            try {
                const response = await fetch('/api/list.php');
                const data = await response.json();
                
                if (data.success && data.data) {
                    const feedbacks = data.data;
                    document.getElementById('totalFeedback').textContent = feedbacks.length;
                    
                    // Calculate average rating
                    const avgRating = feedbacks.reduce((sum, f) => sum + parseInt(f.rating), 0) / feedbacks.length;
                    document.getElementById('avgRating').textContent = avgRating.toFixed(1);
                    
                    // Update charts
                    updateCharts(feedbacks);
                    
                    // Update recent feedback
                    updateRecentFeedback(feedbacks.slice(0, 5));
                }
            } catch (error) {
                console.error('Error fetching feedback stats:', error);
            }
        }

        // Update progress bar
        function updateProgressBar(type, value) {
            document.getElementById(`${type}Bar`).style.width = `${value}%`;
            document.getElementById(`${type}Value`).textContent = value.toFixed(1);
            
            // Change color based on value
            const bar = document.getElementById(`${type}Bar`);
            if (value > 80) {
                bar.classList.remove('bg-blue-600', 'bg-purple-600', 'bg-green-600');
                bar.classList.add('bg-red-600');
            }
        }

        // Initialize charts
        const feedbackCtx = document.getElementById('feedbackChart').getContext('2d');
        const feedbackChart = new Chart(feedbackCtx, {
            type: 'line',
            data: {
                labels: [],
                datasets: [{
                    label: 'Feedback Count',
                    data: [],
                    borderColor: 'rgb(59, 130, 246)',
                    backgroundColor: 'rgba(59, 130, 246, 0.1)',
                    tension: 0.4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true
            }
        });

        const ratingCtx = document.getElementById('ratingChart').getContext('2d');
        const ratingChart = new Chart(ratingCtx, {
            type: 'doughnut',
            data: {
                labels: ['5 Stars', '4 Stars', '3 Stars', '2 Stars', '1 Star'],
                datasets: [{
                    data: [0, 0, 0, 0, 0],
                    backgroundColor: [
                        'rgb(34, 197, 94)',
                        'rgb(59, 130, 246)',
                        'rgb(234, 179, 8)',
                        'rgb(249, 115, 22)',
                        'rgb(239, 68, 68)'
                    ]
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true
            }
        });

        // Update charts with data
        function updateCharts(feedbacks) {
            // Rating distribution
            const ratings = [0, 0, 0, 0, 0];
            feedbacks.forEach(f => {
                ratings[5 - parseInt(f.rating)]++;
            });
            ratingChart.data.datasets[0].data = ratings;
            ratingChart.update();

            // Feedback over time (last 7 days)
            const last7Days = [];
            const counts = [];
            for (let i = 6; i >= 0; i--) {
                const date = new Date();
                date.setDate(date.getDate() - i);
                const dateStr = date.toISOString().split('T')[0];
                last7Days.push(dateStr);
                
                const count = feedbacks.filter(f => 
                    f.created_at.startsWith(dateStr)
                ).length;
                counts.push(count);
            }
            
            feedbackChart.data.labels = last7Days;
            feedbackChart.data.datasets[0].data = counts;
            feedbackChart.update();
        }

        // Update recent feedback
        function updateRecentFeedback(feedbacks) {
            const container = document.getElementById('recentFeedback');
            container.innerHTML = feedbacks.map(f => `
                <div class="border-l-4 border-blue-500 pl-4 py-2">
                    <p class="font-semibold">${f.name}</p>
                    <p class="text-sm text-gray-600">${f.comment}</p>
                    <p class="text-xs text-gray-400 mt-1">
                        ${f.rating} ⭐ • ${new Date(f.created_at).toLocaleString()}
                    </p>
                </div>
            `).join('');
        }

        // Simulate system logs
        function updateSystemLogs() {
            const logs = [
                '[INFO] Application started successfully',
                '[INFO] Database connection established',
                '[INFO] Health check passed',
                '[DEBUG] Processing feedback submission',
                '[INFO] Feedback saved to database'
            ];
            
            const container = document.getElementById('systemLogs');
            container.innerHTML = logs.map(log => `
                <div class="text-gray-700 hover:bg-gray-50 p-1 rounded">
                    ${log}
                </div>
            `).join('');
        }

        // Initial load and refresh every 30 seconds
        fetchHealthData();
        fetchFeedbackStats();
        updateSystemLogs();
        
        setInterval(fetchHealthData, 30000);
        setInterval(fetchFeedbackStats, 30000);
    </script>
</body>
</html>