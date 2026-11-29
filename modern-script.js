/**
 * Elevate Workforce Solutions - Modern Interactive Scripts
 */

document.addEventListener('DOMContentLoaded', () => {
    initBackToTop();
    initMobileNavEnhancements();
    initGlobalAuth();
});

/**
 * Back to Top Floating Button
 */
function initBackToTop() {
    const btn = document.getElementById('backToTop');
    if (!btn) return;

    window.addEventListener('scroll', () => {
        if (window.scrollY > 350) {
            btn.classList.add('show');
        } else {
            btn.classList.remove('show');
        }
    }, { passive: true });

    btn.addEventListener('click', (e) => {
        e.preventDefault();
        window.scrollTo({
            top: 0,
            behavior: 'smooth'
        });
    });
}

/**
 * Mobile Navigation Enhancements
 */
function initMobileNavEnhancements() {
    const navLinks = document.querySelectorAll('.navbar-modern .nav-link:not(.dropdown-toggle)');
    const navCollapse = document.getElementById('navbarNav');
    
    if (navCollapse && window.bootstrap) {
        navLinks.forEach(link => {
            link.addEventListener('click', () => {
                if (window.innerWidth < 992 && navCollapse.classList.contains('show')) {
                    const bsCollapse = bootstrap.Collapse.getInstance(navCollapse);
                    if (bsCollapse) bsCollapse.hide();
                }
            });
        });
    }
}

/**
 * Global Candidate Authentication Persistence
 */
function initGlobalAuth() {
    const authContainer = document.getElementById('navAuthSection');
    const userStr = sessionStorage.getItem('elevate_candidate_session') || localStorage.getItem('elevate_candidate_session') || localStorage.getItem('elevate_user');
    
    if (!authContainer) return;

    if (userStr) {
        try {
            const user = JSON.parse(userStr);
            // Only render if role is candidate
            if (user && user.role && user.role !== 'candidate' && user.role !== 'Candidate') return;
            const name = user.name || user.username || 'Candidate';
            const initial = name.charAt(0).toUpperCase();

            authContainer.innerHTML = `
                <div class="dropdown">
                    <button class="btn user-dropdown-btn dropdown-toggle d-flex align-items-center gap-2 border-0 bg-transparent py-1 px-2" type="button" id="globalUserMenuBtn" data-bs-toggle="dropdown" aria-expanded="false">
                        <span id="globalUserAvatar" class="user-avatar-badge" style="width: 36px; height: 36px; display: inline-flex; align-items: center; justify-content: center; background: #2457a7; color: white; border-radius: 50%; font-weight: 700; font-size: 0.95rem;"></span>
                        <span id="globalUserName" class="d-inline-block text-truncate fw-semibold text-slate-800" style="max-width: 140px;"></span>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-3 p-2" aria-labelledby="globalUserMenuBtn" style="min-width: 200px;">
                        <li class="px-3 py-2 border-bottom mb-1">
                            <small class="text-muted d-block" style="font-size: 0.75rem;">Signed in as</small>
                            <strong id="globalUserMenuName" class="text-dark d-block text-truncate" style="max-width: 170px;"></strong>
                        </li>
                        <li><a class="dropdown-item rounded-2 py-2" href="userdashboard.html"><i class="bi bi-grid-1x2 text-primary me-2"></i> Dashboard</a></li>
                        <li><a class="dropdown-item rounded-2 py-2" href="profile.html"><i class="bi bi-person-gear text-info me-2"></i> Profile</a></li>
                        <li><a class="dropdown-item rounded-2 py-2" href="applications.html"><i class="bi bi-file-earmark-text text-success me-2"></i> Applications</a></li>
                        <li><hr class="dropdown-divider my-1"></li>
                        <li><a class="dropdown-item rounded-2 py-2 text-danger" href="javascript:void(0)" onclick="logoutUser()"><i class="bi bi-box-arrow-right text-danger me-2"></i> Logout</a></li>
                    </ul>
                </div>
            `;
            document.getElementById('globalUserAvatar').textContent = initial;
            document.getElementById('globalUserName').textContent = name;
            document.getElementById('globalUserMenuName').textContent = name;
        } catch(e) {
            console.error('Error parsing session user', e);
        }
    }
}

function logoutUser() {
    sessionStorage.removeItem('elevate_candidate_session');
    localStorage.removeItem('elevate_candidate_session');
    sessionStorage.removeItem('elevate_user');
    localStorage.removeItem('elevate_user');
    window.location.href = 'login.html';
}

/**
 * Universal In-Page Toast Interceptor
 * Ensures no browser dialogs ("shahompraksh.github.io says") can pop up
 */
(function() {
    window.alert = function(message) {
        if (!message) return;
        let container = document.getElementById('globalSystemToastContainer');
        if (!container) {
            container = document.createElement('div');
            container.id = 'globalSystemToastContainer';
            container.style.position = 'fixed';
            container.style.top = '24px';
            container.style.left = '50%';
            container.style.transform = 'translateX(-50%)';
            container.style.zIndex = '999999';
            container.style.maxWidth = '92%';
            container.style.width = '420px';
            container.style.pointerEvents = 'none';
            document.body.appendChild(container);
        }

        const toast = document.createElement('div');
        toast.className = 'alert alert-primary alert-dismissible fade show rounded-4 py-3 px-4 shadow-lg border-0 d-flex align-items-center justify-content-between mb-2';
        toast.style.background = '#ffffff';
        toast.style.borderLeft = '4px solid #2457a7';
        toast.style.boxShadow = '0 12px 36px rgba(15, 23, 42, 0.16)';
        toast.style.color = '#0f172a';
        toast.style.pointerEvents = 'auto';
        const messageRow = document.createElement('div');
        messageRow.className = 'd-flex align-items-center gap-2';
        const icon = document.createElement('i');
        icon.className = 'bi bi-info-circle-fill text-primary fs-5';
        const text = document.createElement('div');
        text.style.fontSize = '0.9rem';
        text.style.fontWeight = '500';
        text.textContent = String(message);
        const closeButton = document.createElement('button');
        closeButton.type = 'button';
        closeButton.className = 'btn-close ms-2';
        closeButton.setAttribute('aria-label', 'Close');
        closeButton.addEventListener('click', () => toast.remove());
        messageRow.append(icon, text);
        toast.append(messageRow, closeButton);
        container.appendChild(toast);
        setTimeout(() => {
            if (toast.parentElement) toast.remove();
        }, 4000);
    };
})();


