// LearnX CourseView
// Migrated from: src/pages/CourseView.tsx (React + TypeScript)
// Migrated to:   src/pages/CourseView.js  (Vanilla JS)

(function initCourseView() {
  let course       = null;
  let activeModule = null;
  let user         = null;
  let isEnrolled   = false;
  let userAnswers  = {};
  let score        = null;
  let isSummarizing = false;

  // Extract course ID from URL: /course/:id
  const courseId = window.location.pathname.split('/course/')[1];

  async function init() {
    user = Auth.getUser();
    if (!user) { window.location.href = '/'; return; }
    renderNavbar();

    try {
      await Courses.fetchCourses();
      course = Courses.getCourse(courseId);
      if (!course) { renderNotFound(); return; }
      activeModule = course.modules?.[0] || null;
      isEnrolled = true; // Default enrolled for demo; real check via DB
      renderPage();
    } catch(e) {
      document.getElementById('course-main').innerHTML =
        '<p style="text-align:center;padding:64px;color:#9ca3af;">Failed to load course.</p>';
    }
    renderChatbot();
  }

  function renderNotFound() {
    document.getElementById('course-main').innerHTML =
      '<div style="text-align:center;padding:80px;"><h2>Course not found</h2><a href="/home" style="color:var(--brand-primary);">Back to courses</a></div>';
  }

  function renderPage() {
    document.title = `LearnX — ${course.title}`;
    renderMain();
    renderSidebar();
    document.getElementById('course-sidebar').style.display = 'block';
    bindModals();
  }

  function renderMain() {
    const main = document.getElementById('course-main');
    if (!main) return;
    const mod = activeModule;

    main.innerHTML = `
      <a href="/home" class="course-back">${Icons.ArrowLeft} Back to Courses</a>

      ${mod ? `
        <div class="video-player">
          ${mod.videoUrl
            ? `<video src="${mod.videoUrl}" controls preload="metadata" id="course-video" style="width:100%;border-radius:16px;background:#000;"></video>`
            : `<div style="width:100%;aspect-ratio:16/9;background:linear-gradient(135deg,#0f172a,#1e293b);border-radius:16px;display:flex;flex-direction:column;align-items:center;justify-content:center;color:#64748b;">
                <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" style="margin-bottom:16px;opacity:0.5;"><circle cx="12" cy="12" r="10"/><polygon points="10,8 16,12 10,16" fill="currentColor" stroke="none"/></svg>
                <p style="font-size:1rem;font-weight:600;">No video uploaded for this module</p>
                <p style="font-size:0.8rem;margin-top:8px;opacity:0.7;">The mentor hasn't added a video yet.</p>
              </div>`
          }
        </div>

        <div class="module-info">
          <div class="module-title-row">
            <div>
              <h2 class="module-name">${escapeHtml(mod.title)}</h2>
              <p class="module-desc">${escapeHtml(mod.description || '')}</p>
            </div>
          </div>

          <div class="module-actions">
            ${mod.notesUrl ? `
              <a href="${mod.notesUrl}" download class="btn-action btn-action-blue">
                ${Icons.Download} Download Notes
              </a>` : ''}
            <button class="btn-action btn-action-blue" id="btn-summarize">
              ${Icons.Sparkles} AI Summarize
            </button>
            <button class="btn-action btn-action-blue" id="btn-code-help">
              ${Icons.FileText} Code Help
            </button>
            ${isEnrolled ? `
              <button class="btn-action btn-action-green" id="btn-complete">
                ${Icons.CheckCircle} Mark Complete
              </button>` : ''}
          </div>

          <div class="ai-panel hidden" id="summary-panel">
            <div class="ai-panel-title">${Icons.Sparkles} AI Summary</div>
            <div class="ai-panel-text" id="summary-text"></div>
          </div>
        </div>
      ` : `
        <div style="text-align:center;padding:64px;color:#9ca3af;">
          <p>No modules available for this course yet.</p>
        </div>
      `}
    `;

    document.getElementById('btn-summarize')?.addEventListener('click', handleSummarize);
    document.getElementById('btn-code-help')?.addEventListener('click', () => {
      document.getElementById('code-help-modal')?.classList.remove('hidden');
    });
    document.getElementById('btn-complete')?.addEventListener('click', handleCompleteModule);
  }

  function renderSidebar() {
    const sidebar = document.getElementById('course-sidebar');
    if (!sidebar || !course) return;
    const progress = Courses.getCourseProgress(user.id, course.id);
    const completedMods = Courses.getCompletedModules(user.id, course.id);

    sidebar.innerHTML = `
      <div style="margin-bottom:24px;">
        <h2 style="font-size:1.25rem;font-weight:800;margin-bottom:4px;">${escapeHtml(course.title)}</h2>
        <p style="font-size:0.875rem;color:#9ca3af;">by ${escapeHtml(course.mentorName)}</p>
      </div>

      <div class="progress-bar-wrap">
        <div class="progress-label">
          <span>Progress</span>
          <span style="color:var(--brand-primary);">${progress}%</span>
        </div>
        <div class="progress-track">
          <div class="progress-fill" id="sidebar-progress-fill" style="width:${progress}%;"></div>
        </div>
      </div>

      <div class="module-list">
        ${(course.modules || []).map((mod, i) => {
          const isDone   = completedMods.includes(mod.id);
          const isActive = activeModule && mod.id === activeModule.id;
          const isLocked = !isEnrolled && i > 0;
          return `
            <div class="module-item ${isActive ? 'active' : ''} ${isDone ? 'completed' : ''}"
                 data-module-id="${mod.id}" ${isLocked ? 'style="opacity:0.5;cursor:not-allowed;"' : ''}>
              <div class="module-item-icon">
                ${isDone
                  ? `<span style="color:#16a34a;">${Icons.CheckCircle}</span>`
                  : isLocked
                    ? `<span style="color:#d1d5db;">${Icons.Lock}</span>`
                    : `<span style="color:var(--brand-primary);">${Icons.Play}</span>`}
              </div>
              <div class="module-item-info">
                <div class="module-item-title">${escapeHtml(mod.title)}</div>
                <div class="module-item-desc">${escapeHtml(mod.description || '')}</div>
              </div>
            </div>`;
        }).join('')}
      </div>

      ${!isEnrolled ? `
        <div class="enroll-cta">
          <h3>Enroll to Learn</h3>
          <p>Get full access to all modules and assignments.</p>
          <button class="btn-blue" id="btn-enroll">Enroll Now — It's Free</button>
        </div>` : ''}

      ${course.assignment && isEnrolled ? `
        <button class="assignment-btn" id="btn-open-assignment">
          ${Icons.Award} Take Assignment
        </button>` : ''}
    `;

    // Bind module clicks
    sidebar.querySelectorAll('.module-item').forEach(el => {
      el.addEventListener('click', () => {
        const modId = el.dataset.moduleId;
        const mod   = course.modules.find(m => m.id === modId);
        if (mod && isEnrolled) {
          activeModule = mod;
          renderMain();
          renderSidebar();
        }
      });
    });

    document.getElementById('btn-enroll')?.addEventListener('click', handleEnroll);
    document.getElementById('btn-open-assignment')?.addEventListener('click', openAssignment);
  }

  async function handleEnroll() {
    try {
      await Courses.enrollInCourse(user.id, course.id);
      isEnrolled = true;
      // Confetti
      launchConfetti();
      renderMain();
      renderSidebar();
    } catch(e) {
      alert('Enrollment failed: ' + e.message);
    }
  }

  async function handleCompleteModule() {
    if (!activeModule) return;
    Courses.markModuleComplete(user.id, course.id, activeModule.id);
    const mods = course.modules;
    const nextIdx = mods.findIndex(m => m.id === activeModule.id) + 1;
    if (nextIdx < mods.length) activeModule = mods[nextIdx];
    renderMain();
    renderSidebar();
  }

  async function handleSummarize() {
    if (isSummarizing || !activeModule) return;
    isSummarizing = true;
    const panel    = document.getElementById('summary-panel');
    const textEl   = document.getElementById('summary-text');
    const btn      = document.getElementById('btn-summarize');
    if (!panel || !textEl) return;
    panel.classList.remove('hidden');
    textEl.textContent = 'Generating summary...';
    if (btn) btn.disabled = true;
    try {
      const summary = await GeminiService.summarizeText(activeModule.description || activeModule.title);
      textEl.textContent = summary;
    } catch {
      textEl.textContent = 'AI summarization requires a Gemini API key. Configure GEMINI_API_KEY in your .env file.';
    } finally {
      isSummarizing = false;
      if (btn) btn.disabled = false;
    }
  }

  // ── Assignment Modal ──
  function openAssignment() {
    userAnswers = {};
    score = null;
    renderAssignmentContent();
    document.getElementById('assignment-modal')?.classList.remove('hidden');
  }

  function renderAssignmentContent() {
    const content = document.getElementById('assignment-content');
    if (!content || !course.assignment) return;
    if (score !== null) {
      const pass = score >= 70;
      content.innerHTML = `
        <div class="score-result">
          <div class="score-circle ${pass ? 'score-pass' : 'score-fail'}">${score}%</div>
          <h3 style="font-size:1.875rem;font-weight:900;">${pass ? '🎉 Passed!' : '😔 Try Again'}</h3>
          <p style="color:#6b7280;margin-top:12px;">${pass ? 'Congratulations! You passed the assignment.' : 'You need 70% to pass. Keep studying!'}</p>
          <button class="btn-blue" style="margin-top:32px;max-width:240px;" id="btn-retry-assignment">
            ${pass ? 'Close' : 'Retry'}
          </button>
        </div>`;
      if (pass) launchConfetti();
      document.getElementById('btn-retry-assignment')?.addEventListener('click', () => {
        if (pass) closeAssignment();
        else { score = null; userAnswers = {}; renderAssignmentContent(); }
      });
      return;
    }

    const qs = course.assignment.questions || [];
    content.innerHTML = `
      <h3 style="font-size:1.75rem;font-weight:900;margin-bottom:8px;">Assignment</h3>
      <p style="color:#9ca3af;margin-bottom:32px;">${qs.length} questions • Score 70% to pass</p>
      <div class="assignment-modal">
        ${qs.map(q => `
          <div class="q-item">
            <div class="q-text">${escapeHtml(q.question)}</div>
            <div class="q-options">
              ${(q.options || []).map(opt => `
                <div class="q-option" data-qid="${q.id}" data-opt="${escapeHtml(opt)}">
                  <div class="q-radio"></div>
                  <span>${escapeHtml(opt)}</span>
                </div>`).join('')}
            </div>
          </div>`).join('')}
      </div>
      <button class="btn-blue" id="btn-submit-assignment">Submit Assignment</button>
    `;

    content.querySelectorAll('.q-option').forEach(opt => {
      opt.addEventListener('click', () => {
        const qid = opt.dataset.qid;
        userAnswers[qid] = opt.dataset.opt;
        content.querySelectorAll(`.q-option[data-qid="${qid}"]`).forEach(o => o.classList.remove('selected'));
        opt.classList.add('selected');
      });
    });

    document.getElementById('btn-submit-assignment')?.addEventListener('click', () => {
      const qs = course.assignment.questions;
      let correct = 0;
      qs.forEach(q => { if (userAnswers[q.id] === q.answer) correct++; });
      score = Math.round((correct / qs.length) * 100);
      renderAssignmentContent();
    });
  }

  function closeAssignment() {
    document.getElementById('assignment-modal')?.classList.add('hidden');
  }

  // ── Code Help Modal ──
  function bindModals() {
    document.getElementById('assignment-backdrop')?.addEventListener('click', closeAssignment);
    document.getElementById('assignment-close').innerHTML = Icons.X;
    document.getElementById('assignment-close')?.addEventListener('click', closeAssignment);

    document.getElementById('code-help-backdrop')?.addEventListener('click', () => document.getElementById('code-help-modal')?.classList.add('hidden'));
    const chClose = document.getElementById('code-help-close');
    if (chClose) { chClose.innerHTML = Icons.X; chClose.addEventListener('click', () => document.getElementById('code-help-modal')?.classList.add('hidden')); }

    document.getElementById('code-help-submit')?.addEventListener('click', async () => {
      const snippet  = document.getElementById('code-snippet-input').value;
      const question = document.getElementById('code-question-input').value;
      const result   = document.getElementById('code-help-result');
      const btn      = document.getElementById('code-help-submit');
      if (!question.trim()) return;
      btn.disabled = true;
      btn.textContent = 'Getting help...';
      result.classList.remove('hidden');
      result.textContent = 'Analyzing...';
      try {
        const response = await GeminiService.getCodeHelp(snippet, question);
        result.textContent = response;
      } catch {
        result.textContent = 'Code help requires a Gemini API key. Configure GEMINI_API_KEY in .env.';
      } finally {
        btn.disabled = false;
        btn.textContent = 'Get Help';
      }
    });
  }

  function launchConfetti() {
    // Simple CSS confetti effect
    const colors = ['#0056D2', '#00419E', '#E1F0FF', '#FFD700', '#16a34a'];
    for (let i = 0; i < 60; i++) {
      const el = document.createElement('div');
      const size = Math.random() * 8 + 4;
      el.style.cssText = `
        position:fixed;z-index:9999;pointer-events:none;
        left:${Math.random()*100}vw;top:-20px;
        width:${size}px;height:${size}px;
        background:${colors[Math.floor(Math.random()*colors.length)]};
        border-radius:${Math.random()>0.5?'50%':'2px'};
        animation:confettiFall ${1.5+Math.random()*1.5}s ease-in forwards;
        opacity:${0.5+Math.random()*0.5};
      `;
      document.body.appendChild(el);
      el.addEventListener('animationend', () => el.remove());
    }
    if (!document.getElementById('confetti-style')) {
      const s = document.createElement('style');
      s.id = 'confetti-style';
      s.textContent = `@keyframes confettiFall{to{transform:translateY(105vh) rotate(720deg);opacity:0;}}`;
      document.head.appendChild(s);
    }
  }

  document.addEventListener('DOMContentLoaded', init);
})();
