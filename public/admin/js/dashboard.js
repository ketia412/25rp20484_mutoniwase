document.addEventListener('DOMContentLoaded', function() {
    loadFeedback();
});

async function loadFeedback() {
    try {
        const response = await fetch('api/feedback.php');
        const result = await response.json();
        
        if (result.success) {
            const feedbackList = document.getElementById('feedbackList');
            feedbackList.innerHTML = ''; // Clear existing content
            
            if (result.data.length === 0) {
                feedbackList.innerHTML = '<tr><td colspan="6" class="text-center">No feedback to display</td></tr>';
                updateCounts({ total: 0, pending: 0, approved: 0 });
                return;
            }
            
            let pendingCount = 0;
            let approvedCount = 0;
            
            result.data.forEach(feedback => {
                if (feedback.status === 'pending') pendingCount++;
                if (feedback.status === 'approved') approvedCount++;
                
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>${escapeHtml(feedback.name)}</td>
                    <td>${escapeHtml(feedback.email)}</td>
                    <td>${escapeHtml(feedback.message)}</td>
                    <td>${'★'.repeat(feedback.rating)}${'☆'.repeat(5-feedback.rating)}</td>
                    <td>
                        <span class="status-badge ${feedback.status}">${feedback.status}</span>
                    </td>
                    <td>${new Date(feedback.created_at).toLocaleString()}</td>
                    <td class="actions">
                        <button onclick="updateStatus('${feedback.id}', 'approved')" 
                                class="btn-approve" ${feedback.status === 'approved' ? 'disabled' : ''}>
                            Approve
                        </button>
                        <button onclick="updateStatus('${feedback.id}', 'rejected')" 
                                class="btn-reject" ${feedback.status === 'rejected' ? 'disabled' : ''}>
                            Reject
                        </button>
                    </td>
                `;
                feedbackList.appendChild(row);
            });
            
            updateCounts({
                total: result.data.length,
                pending: pendingCount,
                approved: approvedCount
            });
            
        } else {
            console.error('Failed to load feedback:', result.message);
            alert('Failed to load feedback. Please try again.');
        }
    } catch (error) {
        console.error('Error loading feedback:', error);
        alert('An error occurred while loading feedback.');
    }
}

async function updateStatus(feedbackId, status) {
    if (!confirm(`Are you sure you want to mark this feedback as ${status}?`)) {
        return;
    }
    
    try {
        const response = await fetch('api/update-status.php', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: `id=${encodeURIComponent(feedbackId)}&status=${status}`
        });
        
        const result = await response.json();
        if (result.success) {
            loadFeedback(); // Refresh the feedback list
        } else {
            alert('Failed to update status: ' + (result.message || 'Unknown error'));
        }
    } catch (error) {
        console.error('Error updating status:', error);
        alert('An error occurred while updating the status.');
    }
}

function updateCounts(counts) {
    const totalCount = document.getElementById('totalCount');
    const pendingCount = document.getElementById('pendingCount');
    const approvedCount = document.getElementById('approvedCount');
    
    if (totalCount) totalCount.textContent = counts.total;
    if (pendingCount) pendingCount.textContent = counts.pending;
    if (approvedCount) approvedCount.textContent = counts.approved;
}

// Helper function to prevent XSS
function escapeHtml(unsafe) {
    if (typeof unsafe !== 'string') return unsafe;
    return unsafe
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#039;");
}
