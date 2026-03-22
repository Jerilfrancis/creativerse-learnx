// LearnX MentorDashboard
// FIXED:
//   #5 - MCQ generation now correctly calls backend /api/ai/generate-mcqs via GeminiService
//   #6 - Publish correctly passes assignment data to backend and refreshes student view

(function initMentorDashboard() {
  let user = null;
  let allCourses = [];
  let currentStep = 1;
  const TOTAL_STEPS = 3;

  // Form state
  let formState = {
    title: '',
    field: FIELDS[0],
    numModules: 3,
    modules: [],
    mcqContent: '',
    numMcqs: 3,
    generatedMcqs: [],
    isGenerating: false,
    isPublishing: false
  };

  function resetForm() {
    currentStep = 1;
    formState = {
      title: '', field: FIELDS[0], numModules: 3,
      modules: Array(3).fill(null).map(() => ({ title: '', description: '', videoUrl: '', notesUrl: '' })),
      mcqContent: '', numMcqs: 3, generatedMcqs: [], isGenerating: false, isPublishing: false
    };
  }

  async function init() {
    // FIX #1: Restore session from server in case localStorage was cleared
    user = await Auth.restoreSession();
    if (!user || user.role !== 'mentor') { window.location.href = '/'; return; }
    renderNavbar();
    resetForm();
    try {
      allCourses = await Courses.fetchCourses();
    } catch {}
    renderDashboard();
    bindCreateModal();
    renderChatbot();
  }

  function getMentorCourses() {
    return allCourses.filter(c => c.mentorId === user.id);
  }

  function renderDashboard() {
    const dash = document.getElementById('mentor-dash');
    if (!dash) return;
    const mentorCourses = getMentorCourses();
    const totalStudents = mentorCourses.reduce((a, c) => a + (c.enrolledCount || 0), 0);

    dash.innerHTML = `
      <header class="mentor-header">
        <span class="section-tag">Mentor Portal</span>
        <h1 style="font-size:clamp(2.5rem,5vw,4rem);font-weight:900;letter-spacing:-0.04em;line-height:1.05;margin-bottom:16px;">
          Welcome back, <span style="color:var(--brand-primary);">${escapeHtml(user.name)}</span>!
        </h1>
        <p style="color:#9ca3af;font-size:1.125rem;font-weight:500;">Create and manage your courses from this dashboard.</p>
      </header>

      <!-- Stats -->
      <div class="mentor-stats-grid">
        <div class="stat-card glass-card">
          <div class="stat-card-value" style="color:var(--brand-primary);">${mentorCourses.length}</div>
          <div class="stat-card-label">Total Courses</div>
        </div>
        <div class="stat-card glass-card">
          <div class="stat-card-value" style="color:#16a34a;">${totalStudents.toLocaleString()}</div>
          <div class="stat-card-label">Total Students</div>
        </div>
        <div class="stat-card glass-card">
          <div class="stat-card-value" style="color:#f59e0b;">${mentorCourses.reduce((a,c)=>(a+(c.modules||[]).length),0)}</div>
          <div class="stat-card-label">Total Modules</div>
        </div>
      </div>

      <!-- Create Button -->
      <button class="create-btn" id="btn-create-course">
        ${Icons.Plus} Create New Course
      </button>

      <!-- Courses List -->
      ${mentorCourses.length === 0 ? `
        <div class="empty-state glass" style="border-radius:48px;border:3px dashed rgba(0,86,210,0.2);">
          <div class="empty-icon">${Icons.BookOpen}</div>
          <h3 class="empty-title" style="color:#cbd5e1;">No Courses Yet</h3>
          <p class="empty-sub">Create your first course to start teaching!</p>
        </div>` : `
        <h2 style="font-size:2rem;font-weight:900;margin-bottom:32px;letter-spacing:-0.02em;">Your Courses</h2>
        <div class="mentor-courses-grid">
          ${mentorCourses.map(c => `
            <div class="mentor-course-card glass-card">
              <div class="mccard-title">${escapeHtml(c.title)}</div>
              <div class="mccard-meta">
                <span>${Icons.Users} ${(c.enrolledCount||0).toLocaleString()} students</span>
                <span>${Icons.BookOpen} ${(c.modules||[]).length} modules</span>
              </div>
              <div style="margin-top:8px;">
                <span style="font-size:0.75rem;color:${c.assignment ? '#16a34a' : '#9ca3af'};">
                  ${c.assignment ? '✓ Assignment included' : '— No assignment'}
                </span>
              </div>
              <div style="margin-top:16px;">
                <span style="font-size:0.75rem;font-weight:700;color:var(--brand-primary);background:var(--brand-accent);padding:6px 16px;border-radius:50px;">${escapeHtml(c.field)}</span>
              </div>
            </div>`).join('')}
        </div>`}
    `;

    document.getElementById('btn-create-course')?.addEventListener('click', openCreateModal);
  }

  // ── Create Course Modal ──
  function openCreateModal() {
    resetForm();
    renderStep();
    document.getElementById('create-modal')?.classList.remove('hidden');
  }

  function closeCreateModal() {
    document.getElementById('create-modal')?.classList.add('hidden');
  }

  function bindCreateModal() {
    document.getElementById('create-backdrop')?.addEventListener('click', closeCreateModal);
    const closeBtn = document.getElementById('create-modal-close');
    if (closeBtn) { closeBtn.innerHTML = Icons.X; closeBtn.addEventListener('click', closeCreateModal); }
  }

  function renderStepIndicator() {
    const el = document.getElementById('step-indicator');
    if (!el) return;
    el.innerHTML = Array.from({length:TOTAL_STEPS}, (_,i) =>
      `<div class="step-dot ${i+1 === currentStep ? 'active' : (i+1 < currentStep ? 'done' : '')}"></div>`
    ).join('');
  }

  function renderStep() {
    renderStepIndicator();
    const content = document.getElementById('create-form-content');
    if (!content) return;
    if (currentStep === 1) renderStep1(content);
    else if (currentStep === 2) renderStep2(content);
    else renderStep3(content);
  }

  function renderStep1(content) {
    content.innerHTML = `
      <h3 class="step-title">Course Details</h3>
      <p class="step-subtitle">Give your course a compelling title and category</p>
      <div class="form-group">
        <label class="form-label">Course Title</label>
        <input type="text" class="form-input" id="s1-title" placeholder="e.g., Complete Python Bootcamp" value="${escapeHtml(formState.title)}" required/>
      </div>
      <div class="form-group">
        <label class="form-label">Field / Category</label>
        <select class="form-input" id="s1-field">
          ${FIELDS.map(f => `<option value="${f}" ${f===formState.field?'selected':''}>${f}</option>`).join('')}
        </select>
      </div>
      <div class="form-group">
        <label class="form-label">Number of Modules</label>
        <select class="form-input" id="s1-nummodules">
          ${[1,2,3,4,5,6,7,8].map(n => `<option value="${n}" ${n===formState.numModules?'selected':''}>${n} Module${n>1?'s':''}</option>`).join('')}
        </select>
      </div>
      <div class="nav-btns">
        <div></div>
        <button class="btn-blue" id="s1-next" style="max-width:200px;">Next ${Icons.ChevronRight}</button>
      </div>
    `;
    document.getElementById('s1-next')?.addEventListener('click', () => {
      const title = document.getElementById('s1-title').value.trim();
      if (!title) { alert('Please enter a course title.'); return; }
      formState.title = title;
      formState.field = document.getElementById('s1-field').value;
      const n = parseInt(document.getElementById('s1-nummodules').value);
      if (n !== formState.numModules) {
        formState.numModules = n;
        formState.modules = Array(n).fill(null).map((_,i) =>
          formState.modules[i] || { title:'', description:'', videoUrl:'', notesUrl:'' }
        );
      }
      currentStep = 2;
      renderStep();
    });
  }

  function renderStep2(content) {
    content.innerHTML = `
      <h3 class="step-title">Course Modules</h3>
      <p class="step-subtitle">Add ${formState.numModules} module${formState.numModules>1?'s':''} with video and notes</p>
      <div class="module-builder" id="module-builder"></div>
      <div class="nav-btns">
        <button class="btn-action btn-action-blue" id="s2-back">Back</button>
        <button class="btn-blue" id="s2-next" style="max-width:200px;">Next ${Icons.ChevronRight}</button>
      </div>
    `;
    renderModuleBuilder();
    document.getElementById('s2-back')?.addEventListener('click', () => { currentStep=1; renderStep(); });
    document.getElementById('s2-next')?.addEventListener('click', () => {
      if (!formState.modules[0]?.title) { alert('Please fill in at least Module 1 title.'); return; }
      currentStep=3; renderStep();
    });
  }

  function renderModuleBuilder() {
    const builder = document.getElementById('module-builder');
    if (!builder) return;
    builder.innerHTML = formState.modules.map((mod, i) => `
      <div class="module-builder-item">
        <div class="module-builder-title">Module ${i+1}</div>
        <div class="form-group">
          <label class="form-label">Title</label>
          <input type="text" class="form-input" data-idx="${i}" data-field="title"
            placeholder="Module title" value="${escapeHtml(mod.title||'')}" style="font-size:0.9rem;padding:14px 20px;"/>
        </div>
        <div class="form-group">
          <label class="form-label">Description</label>
          <input type="text" class="form-input" data-idx="${i}" data-field="description"
            placeholder="What will students learn?" value="${escapeHtml(mod.description||'')}" style="font-size:0.9rem;padding:14px 20px;"/>
        </div>
        <div class="form-group">
          <label class="form-label">Video File</label>
          <div class="upload-area" id="video-upload-${i}">
            <input type="file" accept="video/*" data-idx="${i}" data-type="video" class="file-input-video"/>
            <div class="upload-label">
              ${Icons.Upload}
              <span id="video-label-${i}">${mod.videoUrl ? 'Video uploaded ✓' : 'Click to upload video'}</span>
            </div>
            <div class="progress-upload hidden" id="video-progress-wrap-${i}">
              <div class="progress-upload-fill" id="video-progress-${i}" style="width:0%;"></div>
            </div>
          </div>
        </div>
        <div class="form-group">
          <label class="form-label">Notes File (PDF/PPT/DOC)</label>
          <div class="upload-area" id="notes-upload-${i}">
            <input type="file" accept=".pdf,.ppt,.pptx,.doc,.docx" data-idx="${i}" data-type="notes" class="file-input-notes"/>
            <div class="upload-label">
              ${Icons.Upload}
              <span id="notes-label-${i}">${mod.notesUrl ? 'Notes uploaded ✓' : 'Click to upload notes (optional)'}</span>
            </div>
          </div>
        </div>
      </div>
    `).join('');

    // Bind text inputs
    builder.querySelectorAll('input[data-field]').forEach(input => {
      input.addEventListener('input', () => {
        const idx   = parseInt(input.dataset.idx);
        const field = input.dataset.field;
        formState.modules[idx][field] = input.value;
      });
    });

    // Bind file uploads
    builder.querySelectorAll('.file-input-video,.file-input-notes').forEach(input => {
      input.addEventListener('change', async () => {
        const file = input.files[0];
        if (!file) return;
        const idx  = parseInt(input.dataset.idx);
        const type = input.dataset.type;
        await handleFileUpload(idx, type, file);
      });
    });
  }

  async function handleFileUpload(idx, type, file) {
    const CHUNK_SIZE = 5 * 1024 * 1024; // 5MB
    const totalChunks = Math.ceil(file.size / CHUNK_SIZE);
    const uploadId = Math.random().toString(36).substr(2, 9);
    const labelEl  = document.getElementById(`${type}-label-${idx}`);
    const progWrap = document.getElementById(`${type}-progress-wrap-${idx}`);
    const progFill = document.getElementById(`${type}-progress-${idx}`);

    if (progWrap) progWrap.classList.remove('hidden');

    try {
      for (let i = 0; i < totalChunks; i++) {
        const start = i * CHUNK_SIZE;
        const end   = Math.min(start + CHUNK_SIZE, file.size);
        const chunk = file.slice(start, end);
        const fd    = new FormData();
        fd.append('chunk', chunk);
        fd.append('uploadId', uploadId);
        fd.append('chunkIndex', i);
        fd.append('totalChunks', totalChunks);
        fd.append('fileName', file.name);
        fd.append('type', type);

        await fetch('/api/upload/chunk', { method: 'POST', body: fd });
        const pct = Math.round(((i+1)/totalChunks)*100);
        if (progFill) progFill.style.width = pct + '%';
        if (labelEl)  labelEl.textContent  = `Uploading... ${pct}%`;
      }

      const res  = await fetch('/api/upload/complete', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ uploadId, fileName: file.name, type, totalChunks })
      });
      const data = await res.json();
      if (type === 'video') formState.modules[idx].videoUrl = data.url;
      else                  formState.modules[idx].notesUrl = data.url;
      if (labelEl) labelEl.textContent = `${type === 'video' ? 'Video' : 'Notes'} uploaded ✓`;
    } catch(e) {
      if (labelEl) labelEl.textContent = 'Upload failed. Try again.';
    } finally {
      if (progWrap) progWrap.classList.add('hidden');
    }
  }

  function renderStep3(content) {
    content.innerHTML = `
      <h3 class="step-title">Assignment (Optional)</h3>
      <p class="step-subtitle">Generate MCQs with AI or skip to publish. A default assignment will be created either way.</p>
      <div class="form-group">
        <label class="form-label">Topic / Content for MCQ Generation</label>
        <textarea class="form-input" id="s3-mcq-content" rows="4" placeholder="Paste your course content, syllabus, or topic description here to generate questions..."
          style="border-radius:20px;resize:vertical;">${escapeHtml(formState.mcqContent)}</textarea>
      </div>
      <div class="form-group">
        <label class="form-label">Number of Questions</label>
        <select class="form-input" id="s3-num-mcqs">
          ${[3,5,10].map(n=>`<option value="${n}" ${n===formState.numMcqs?'selected':''}>${n} Questions</option>`).join('')}
        </select>
      </div>
      <button class="btn-action btn-action-blue" id="s3-generate" style="margin-bottom:24px;">
        ${Icons.Sparkles} Generate MCQs with AI
      </button>
      <div id="mcq-preview"></div>
      <div class="nav-btns">
        <button class="btn-action btn-action-blue" id="s3-back">Back</button>
        <button class="btn-blue" id="s3-publish" style="max-width:240px;">
          ${Icons.CheckCircle} Publish Course
        </button>
      </div>
    `;

    if (formState.generatedMcqs.length > 0) renderMCQPreview();

    document.getElementById('s3-back')?.addEventListener('click', () => { currentStep=2; renderStep(); });
    // FIX #5: generate MCQs via backend
    document.getElementById('s3-generate')?.addEventListener('click', handleGenerateMCQs);
    // FIX #6: publish properly
    document.getElementById('s3-publish')?.addEventListener('click', handlePublish);
  }

  // FIX #5: MCQ generation calls backend via GeminiService (which now routes to /api/ai/generate-mcqs)
  async function handleGenerateMCQs() {
    const content = document.getElementById('s3-mcq-content').value.trim();
    if (!content) { alert('Please paste some content to generate questions from.'); return; }
    formState.mcqContent = content;
    formState.numMcqs = parseInt(document.getElementById('s3-num-mcqs').value);
    const btn = document.getElementById('s3-generate');
    btn.disabled = true;
    btn.textContent = 'Generating questions...';

    // Show loading state
    const preview = document.getElementById('mcq-preview');
    preview.innerHTML = `<div style="text-align:center;padding:24px;color:#9ca3af;">
      <div style="width:32px;height:32px;border:3px solid var(--brand-primary);border-top-color:transparent;border-radius:50%;animation:spin 0.8s linear infinite;margin:0 auto 12px;"></div>
      Generating ${formState.numMcqs} questions with AI...
    </div>
    <style>@keyframes spin{to{transform:rotate(360deg);}}</style>`;

    try {
      // GeminiService.generateMCQs now calls /api/ai/generate-mcqs (backend)
      const questions = await GeminiService.generateMCQs(content, formState.numMcqs);
      if (!questions || questions.length === 0) {
        throw new Error('No questions returned');
      }
      formState.generatedMcqs = questions;
      renderMCQPreview();
    } catch(e) {
      // Show error but allow publish with fallback questions
      preview.innerHTML = `
        <div style="padding:16px;background:rgba(239,68,68,0.1);border-radius:16px;margin-bottom:16px;">
          <p style="color:#ef4444;font-size:0.875rem;font-weight:600;">⚠ AI generation failed: ${escapeHtml(e.message)}</p>
          <p style="color:#9ca3af;font-size:0.8rem;margin-top:4px;">Make sure GEMINI_API_KEY is set in your .env file. Default questions will be used when you publish.</p>
        </div>`;
    } finally {
      btn.disabled = false;
      btn.innerHTML = `${Icons.Sparkles} Generate MCQs with AI`;
    }
  }

  function renderMCQPreview() {
    const preview = document.getElementById('mcq-preview');
    if (!preview) return;
    const qs = formState.generatedMcqs;
    if (!qs.length) return;
    preview.innerHTML = `
      <div style="padding:24px;background:rgba(22,163,74,0.1);border:1px solid rgba(22,163,74,0.3);border-radius:24px;margin-bottom:24px;">
        <p style="font-size:0.875rem;font-weight:700;color:#16a34a;margin-bottom:16px;">✓ ${qs.length} Questions Generated Successfully</p>
        ${qs.map((q,i) => `
          <div style="margin-bottom:16px;padding:12px;background:rgba(255,255,255,0.05);border-radius:12px;">
            <p style="font-weight:700;font-size:0.875rem;margin-bottom:6px;">${i+1}. ${escapeHtml(q.question)}</p>
            <div style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:4px;">
              ${(q.options||[]).map(opt => `<span style="font-size:0.75rem;padding:3px 10px;background:rgba(0,86,210,0.1);border-radius:8px;">${escapeHtml(opt)}</span>`).join('')}
            </div>
            <p style="font-size:0.75rem;color:#16a34a;margin-top:4px;">✓ Correct: ${escapeHtml(q.answer)}</p>
          </div>`).join('')}
      </div>`;
  }

  // FIX #6: Publish correctly sends assignment and refreshes course list
  async function handlePublish() {
    const btn = document.getElementById('s3-publish');
    btn.disabled = true;
    btn.textContent = 'Publishing...';
    try {
      // Build modules list (only those with a title)
      const validModules = formState.modules.filter(m => m.title && m.title.trim());
      if (validModules.length === 0) {
        alert('Please go back and add at least one module with a title.');
        return;
      }

      // Build course payload — assignment included if MCQs were generated
      const courseData = {
        title: formState.title,
        field: formState.field,
        mentorId: user.id,
        mentorName: user.name,
        thumbnail: `https://picsum.photos/seed/${Date.now()}/800/600`,
        modules: validModules
      };

      // Include generated MCQs so backend saves them (not the auto-generated fallback)
      if (formState.generatedMcqs.length > 0) {
        courseData.assignment = {
          questions: formState.generatedMcqs,
          attemptsAllowed: 3
        };
      }

      // POST to backend — creates course + modules + assignment
      const result = await Courses.addCourse(courseData);

      // FIX #6: Refresh course list so student view shows the new course
      allCourses = await Courses.fetchCourses();

      closeCreateModal();
      renderDashboard();
      launchConfetti();

      // Show success message
      setTimeout(() => {
        const dash = document.getElementById('mentor-dash');
        if (dash) {
          const banner = document.createElement('div');
          banner.style.cssText = 'position:fixed;top:24px;left:50%;transform:translateX(-50%);background:#16a34a;color:white;padding:16px 32px;border-radius:50px;font-weight:700;z-index:9999;box-shadow:0 8px 32px rgba(0,0,0,0.3);';
          banner.textContent = '🎉 Course published! Students can now enroll.';
          document.body.appendChild(banner);
          setTimeout(() => banner.remove(), 4000);
        }
      }, 500);

    } catch(e) {
      alert('Failed to publish course: ' + e.message);
    } finally {
      if (btn) { btn.disabled = false; btn.innerHTML = `${Icons.CheckCircle} Publish Course`; }
    }
  }

  function launchConfetti() {
    const colors = ['#0056D2','#00419E','#E1F0FF','#FFD700','#16a34a'];
    for (let i = 0; i < 80; i++) {
      const el = document.createElement('div');
      const size = Math.random()*8+4;
      el.style.cssText = `position:fixed;z-index:9999;pointer-events:none;left:${Math.random()*100}vw;top:-20px;width:${size}px;height:${size}px;background:${colors[Math.floor(Math.random()*colors.length)]};border-radius:${Math.random()>0.5?'50%':'2px'};animation:confettiFall ${1.5+Math.random()*1.5}s ease-in forwards;opacity:${0.5+Math.random()*0.5};`;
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
