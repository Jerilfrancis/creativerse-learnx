// LearnX StudentHome
// Migrated from: src/pages/StudentHome.tsx (React + TypeScript)
// Migrated to:   src/pages/StudentHome.js  (Vanilla JS)

(function initStudentHome() {
  let allCourses = [];
  let selectedField = null;
  let searchQuery   = '';

  async function init() {
    // FIX #1: Restore session from server in case localStorage was cleared
    const user = await Auth.restoreSession();
    if (!user || user.role !== 'student') { window.location.href = '/'; return; }

    renderNavbar();
    injectIcons();

    const nameEl = document.getElementById('user-name-display');
    if (nameEl) nameEl.innerHTML = `<span style="background:linear-gradient(135deg,var(--brand-primary),var(--brand-secondary));-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;">${escapeHtml(user.name)}</span>`;

    renderFilterPills();
    bindSearch();

    try {
      allCourses = await Courses.fetchCourses();
      renderCourses();
    } catch (e) {
      document.getElementById('courses-container').innerHTML =
        '<p style="text-align:center;padding:64px;color:#9ca3af;">Failed to load courses. Make sure the Flask server is running.</p>';
    }
    renderChatbot();
  }

  function injectIcons() {
    const si = document.getElementById('search-icon-el');
    if (si) si.innerHTML = Icons.Search;
  }

  function renderFilterPills() {
    const container = document.getElementById('filter-pills');
    if (!container) return;
    const allBtn = `<button class="filter-pill active-dark" data-field="">All Courses</button>`;
    const fieldBtns = FIELDS.map(f =>
      `<button class="filter-pill inactive" data-field="${escapeHtml(f)}">${f}</button>`
    ).join('');
    container.innerHTML = allBtn + fieldBtns;
    container.addEventListener('click', e => {
      const btn = e.target.closest('.filter-pill');
      if (!btn) return;
      selectedField = btn.dataset.field || null;
      container.querySelectorAll('.filter-pill').forEach(b => {
        b.className = 'filter-pill ' + (b === btn ? (selectedField ? 'active-blue' : 'active-dark') : 'inactive');
      });
      renderCourses();
    });
  }

  function bindSearch() {
    const input = document.getElementById('search-input');
    if (!input) return;
    input.addEventListener('input', e => {
      searchQuery = e.target.value;
      renderCourses();
    });
  }

  function getFilteredCourses() {
    return allCourses.filter(c => {
      const matchField  = !selectedField || c.field === selectedField;
      const matchSearch = !searchQuery ||
        c.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
        (c.mentorName || '').toLowerCase().includes(searchQuery.toLowerCase());
      return matchField && matchSearch;
    });
  }

  function renderCourses() {
    const container = document.getElementById('courses-container');
    if (!container) return;
    const filtered = getFilteredCourses();

    if (filtered.length === 0) {
      container.innerHTML = `
        <div class="empty-state glass" style="border-radius:60px;border:4px dashed #f3f4f6;">
          <div class="empty-icon">${Icons.Search}</div>
          <h3 class="empty-title">No results found</h3>
          <p class="empty-sub">Try adjusting your search or filters to find what you need.</p>
        </div>`;
      return;
    }

    const fieldsToShow = FIELDS.filter(f => !selectedField || f === selectedField);
    let html = '<div class="courses-section">';
    fieldsToShow.forEach(field => {
      const fieldCourses = filtered.filter(c => c.field === field);
      if (fieldCourses.length === 0) return;
      html += `
        <div class="field-section">
          <div class="field-header">
            <h2 class="field-heading">${field}</h2>
            <div class="field-divider"></div>
            <span class="field-badge">${fieldCourses.length} Available</span>
          </div>
          <div class="course-grid">
            ${fieldCourses.map(course => renderCourseCard(course)).join('')}
          </div>
        </div>`;
    });
    html += '</div>';
    container.innerHTML = html;
  }

  function renderCourseCard(course) {
    const enrolled = course.enrolledCount || 0;
    return `
      <div class="course-card glass-card">
        <div class="course-thumb">
          <img src="${course.thumbnail || 'https://picsum.photos/seed/' + course.id + '/800/600'}"
               alt="${escapeHtml(course.title)}" referrerpolicy="no-referrer" loading="lazy"/>
          <div class="course-thumb-overlay"></div>
          <div class="course-thumb-badge">${escapeHtml(course.field)}</div>
        </div>
        <div class="course-body">
          <div class="course-mentor">
            <div class="course-mentor-icon">${Icons.Users}</div>
            <span class="course-mentor-name">${escapeHtml(course.mentorName)}</span>
          </div>
          <h3 class="course-title">${escapeHtml(course.title)}</h3>
          <div class="course-footer">
            <div class="course-stats">
              ${Icons.Users}
              <span>${enrolled.toLocaleString()} enrolled</span>
            </div>
            <a href="/course/${course.id}" class="course-btn">${Icons.ArrowRight}</a>
          </div>
        </div>
      </div>`;
  }

  document.addEventListener('DOMContentLoaded', init);
})();
