// LearnX LandingPage
// Migrated from: src/pages/LandingPage.tsx (React + Framer Motion + TypeScript)
// Migrated to:   src/pages/LandingPage.js  (Vanilla JS)

(function initLandingPage() {
  let authMode = 'login';
  let selectedRole = 'student';
  let isLoading = false;

  async function init() {
    // FIX #1: Try to restore session from server first (handles page refresh after login)
    const user = await Auth.restoreSession();
    if (user) {
      window.location.href = user.role === 'student' ? '/home' : '/dashboard';
      return;
    }
    renderNavbar();
    renderFields();
    renderFeatures();
    injectIcons();
    bindAuthModal();
    bindHeroButtons();
    startAutoModal();
  }

  function injectIcons() {
    const heroSparkle = document.getElementById('hero-sparkle-icon');
    if (heroSparkle) heroSparkle.innerHTML = Icons.Sparkles;
    const featZap = document.getElementById('feat-zap-icon');
    if (featZap) featZap.innerHTML = Icons.Zap;
    const modalLogo = document.getElementById('modal-logo-icon');
    if (modalLogo) modalLogo.innerHTML = Icons.BookOpen;
    const modalClose = document.getElementById('modal-close');
    if (modalClose) modalClose.innerHTML = Icons.X;
  }

  function renderFields() {
    const grid = document.getElementById('fields-grid');
    if (!grid) return;
    grid.innerHTML = FIELDS.map((field, i) => `
      <div class="field-card glass-card" style="animation-delay:${i * 0.05}s;">
        <div class="field-icon-box">${Icons.BookOpen}</div>
        <h3 class="field-title">${field}</h3>
        <p class="field-desc">Master the core concepts and advanced techniques in ${field.toLowerCase()}.</p>
        <div class="field-link">View Courses ${Icons.ArrowRight}</div>
        <div class="field-number">0${i + 1}</div>
      </div>
    `).join('');
    grid.querySelectorAll('.field-link').forEach((link, i) => {
      link.style.cursor = 'pointer';
      link.addEventListener('click', () => openModal('signup'));
    });
  }

  function renderFeatures() {
    const list = document.getElementById('features-list');
    if (!list) return;
    const features = [
      { title: 'AI-Powered Tutoring',    desc: 'Get instant explanations and code help from our integrated AI assistant.', icon: Icons.Sparkles },
      { title: 'Interactive Assignments', desc: 'Test your knowledge with dynamic MCQs generated from course content.',       icon: Icons.Award },
      { title: 'Progress Tracking',       desc: 'Visualize your learning journey with animated progress bars and milestones.', icon: Icons.Zap },
    ];
    list.innerHTML = features.map(f => `
      <div class="feature-item">
        <div class="feature-icon-box">${f.icon}</div>
        <div>
          <h4 class="feature-title">${f.title}</h4>
          <p class="feature-desc">${f.desc}</p>
        </div>
      </div>
    `).join('');
  }

  function bindHeroButtons() {
    document.getElementById('btn-start-learning')?.addEventListener('click', () => openModal('signup', 'student'));
    document.getElementById('btn-become-mentor')?.addEventListener('click', () => openModal('login', 'mentor'));
  }

  function startAutoModal() {
    const seen = localStorage.getItem('learnx_seen_modal');
    if (!seen) {
      setTimeout(() => {
        openModal('signup');
        localStorage.setItem('learnx_seen_modal', 'true');
      }, 3000);
    }
  }

  // ── Auth Modal ──
  function openModal(mode, role) {
    authMode = mode || 'login';
    if (role) selectedRole = role;
    updateModalUI();
    document.getElementById('auth-modal')?.classList.remove('hidden');
    clearError();
  }

  function closeModal() {
    document.getElementById('auth-modal')?.classList.add('hidden');
  }

  function updateModalUI() {
    const titleEl  = document.getElementById('modal-title');
    const submitEl = document.getElementById('auth-submit-btn');
    const toggleEl = document.getElementById('auth-toggle-mode');
    const nameField = document.getElementById('field-name');

    if (titleEl)  titleEl.textContent  = authMode === 'login' ? 'Welcome' : 'Join Us';
    if (submitEl) submitEl.textContent = authMode === 'login' ? 'Sign In' : 'Join Now';
    if (toggleEl) toggleEl.textContent = authMode === 'login' ? "New here? Create Account" : "Already a member? Sign In";
    if (nameField) nameField.classList.toggle('hidden', authMode !== 'signup');

    document.querySelectorAll('.role-tab').forEach(tab => {
      tab.classList.toggle('active', tab.dataset.role === selectedRole);
    });
  }

  function showError(msg) {
    const errEl  = document.getElementById('auth-error');
    const errTxt = document.getElementById('auth-error-text');
    if (errEl && errTxt) { errTxt.textContent = msg; errEl.classList.remove('hidden'); }
  }

  function clearError() {
    document.getElementById('auth-error')?.classList.add('hidden');
  }

  function setLoading(loading) {
    isLoading = loading;
    const btn = document.getElementById('auth-submit-btn');
    if (!btn) return;
    if (loading) {
      btn.innerHTML = '<div class="spinner"></div>';
      btn.disabled = true;
    } else {
      btn.textContent = authMode === 'login' ? 'Sign In' : 'Join Now';
      btn.disabled = false;
    }
  }

  function bindAuthModal() {
    document.getElementById('modal-backdrop')?.addEventListener('click', closeModal);
    document.getElementById('modal-close')?.addEventListener('click', closeModal);

    document.querySelectorAll('.role-tab').forEach(tab => {
      tab.addEventListener('click', () => {
        selectedRole = tab.dataset.role;
        clearError();
        updateModalUI();
      });
    });

    document.getElementById('auth-toggle-mode')?.addEventListener('click', () => {
      authMode = authMode === 'login' ? 'signup' : 'login';
      clearError();
      updateModalUI();
    });

    document.getElementById('auth-form')?.addEventListener('submit', async e => {
      e.preventDefault();
      if (isLoading) return;
      clearError();
      setLoading(true);
      const name     = document.getElementById('input-name')?.value.trim();
      const email    = document.getElementById('input-email').value.trim();
      const password = document.getElementById('input-password').value;
      try {
        let user;
        if (authMode === 'login') {
          user = await Auth.login(email, password, selectedRole);
        } else {
          user = await Auth.signup(name, email, password, selectedRole);
        }
        closeModal();
        window.location.href = user.role === 'student' ? '/home' : '/dashboard';
      } catch (err) {
        showError(err.message);
      } finally {
        setLoading(false);
      }
    });

    window.addEventListener('open-auth', e => {
      const detail = e.detail || {};
      openModal(detail.mode || 'login', detail.role);
    });
  }

  document.addEventListener('DOMContentLoaded', init);
})();
