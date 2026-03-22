// LearnX Navbar Component
// Migrated from: src/components/Navbar.tsx (React/TypeScript)
// Migrated to:   src/components/Navbar.js  (Vanilla JS)

function renderNavbar(containerId = 'navbar-root') {
  const user = Auth.getUser();
  const currentPath = window.location.pathname;

  const html = `
    <nav class="navbar glass">
      <a href="/" class="navbar-logo">
        <div class="navbar-logo-icon">
          ${Icons.BookOpen}
        </div>
        <span class="navbar-logo-text">Learn<span>X</span></span>
      </a>
      <div class="navbar-actions">
        ${user ? `
          ${user.role === 'student' ? `
            <a href="/home" class="nav-link">
              <span style="width:16px;height:16px;">${Icons.BookOpen}</span>
              My Courses
            </a>
          ` : `
            <a href="/dashboard" class="nav-link">
              <span style="width:16px;height:16px;">${Icons.LayoutDashboard}</span>
              Dashboard
            </a>
          `}
          <div class="navbar-divider"></div>
          <div style="display:flex;align-items:center;gap:12px;">
            <div class="navbar-user-info">
              <span class="navbar-user-name">${escapeHtml(user.name)}</span>
              <span class="navbar-user-role">${user.role}</span>
            </div>
            <button class="btn-logout" id="btn-logout" title="Sign out">
              <span style="width:20px;height:20px;display:block;">${Icons.LogOut}</span>
            </button>
          </div>
        ` : `
          <button class="btn-signin" id="btn-signin">Sign In</button>
          <button class="btn-getstarted" id="btn-getstarted">Get Started</button>
        `}
      </div>
    </nav>
  `;

  const container = document.getElementById(containerId);
  if (container) container.innerHTML = html;

  // Bind events
  const logoutBtn = document.getElementById('btn-logout');
  if (logoutBtn) {
    logoutBtn.addEventListener('click', () => {
      Auth.logout();
      window.location.href = '/';
    });
  }

  const signinBtn = document.getElementById('btn-signin');
  if (signinBtn) {
    signinBtn.addEventListener('click', () => {
      window.dispatchEvent(new CustomEvent('open-auth', { detail: { mode: 'login' } }));
    });
  }

  const getStartedBtn = document.getElementById('btn-getstarted');
  if (getStartedBtn) {
    getStartedBtn.addEventListener('click', () => {
      window.dispatchEvent(new CustomEvent('open-auth', { detail: { mode: 'signup' } }));
    });
  }
}

function escapeHtml(str) {
  const div = document.createElement('div');
  div.appendChild(document.createTextNode(str || ''));
  return div.innerHTML;
}

// Re-render on auth change
window.addEventListener('auth-change', () => renderNavbar());
