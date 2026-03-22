// LearnX Courses Module
// Migrated from: src/hooks/useCourses.tsx (React Context + TypeScript)
// Migrated to:   src/hooks/useCourses.js  (Vanilla JS module)

const Courses = (() => {
  let _courses = [];
  const PROGRESS_KEY_PREFIX = 'learnx_progress_';

  async function fetchCourses() {
    const res = await fetch('/api/get-courses', { credentials: 'include' });
    if (!res.ok) throw new Error('Failed to fetch courses');
    _courses = await res.json();
    window.dispatchEvent(new CustomEvent('courses-updated', { detail: { courses: _courses } }));
    return _courses;
  }

  function getCourses() {
    return _courses;
  }

  function getCourse(id) {
    return _courses.find(c => c.id === id) || null;
  }

  async function addCourse(courseData) {
    const res = await fetch('/api/courses', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(courseData),
      credentials: 'include'
    });
    if (!res.ok) {
      const err = await res.json();
      throw new Error(err.error || 'Failed to create course');
    }
    const result = await res.json();
    await fetchCourses(); // refresh
    return result;
  }

  async function enrollInCourse(userId, courseId) {
    const res = await fetch('/api/enroll', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ userId, courseId }),
      credentials: 'include'
    });
    if (!res.ok) {
      const err = await res.json();
      throw new Error(err.error || 'Enrollment failed');
    }
    return res.json();
  }

  // Progress stored locally (per-user-per-course)
  function getProgressKey(userId, courseId) {
    return `${PROGRESS_KEY_PREFIX}${userId}_${courseId}`;
  }

  function getCompletedModules(userId, courseId) {
    try {
      const raw = localStorage.getItem(getProgressKey(userId, courseId));
      return raw ? JSON.parse(raw) : [];
    } catch {
      return [];
    }
  }

  function markModuleComplete(userId, courseId, moduleId) {
    const completed = getCompletedModules(userId, courseId);
    if (!completed.includes(moduleId)) {
      completed.push(moduleId);
      localStorage.setItem(getProgressKey(userId, courseId), JSON.stringify(completed));
      // Also sync to server
      fetch('/api/progress', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ userId, courseId, moduleId }),
        credentials: 'include'
      }).catch(() => {});
    }
    return completed;
  }

  function getCourseProgress(userId, courseId) {
    const course = getCourse(courseId);
    if (!course || !course.modules || course.modules.length === 0) return 0;
    const completed = getCompletedModules(userId, courseId);
    return Math.round((completed.length / course.modules.length) * 100);
  }

  return {
    fetchCourses,
    getCourses,
    getCourse,
    addCourse,
    enrollInCourse,
    getCompletedModules,
    markModuleComplete,
    getCourseProgress
  };
})();
