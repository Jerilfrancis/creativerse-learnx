// LearnX Auth Module
// FIXED #1: Login/signup now persists correctly via:
//   - localStorage for client-side state (fast reads)
//   - Flask session (server-side, persistent via session.permanent = True)
//   - /api/auth/me to restore session on page reload if localStorage is cleared

const Auth = (() => {
  const STORAGE_KEY = 'learnx_user';

  function getUser() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch {
      return null;
    }
  }

  function setUser(user) {
    if (user) {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(user));
    } else {
      localStorage.removeItem(STORAGE_KEY);
      localStorage.removeItem('learnx_seen_modal');
    }
    window.dispatchEvent(new CustomEvent('auth-change', { detail: { user } }));
  }

  async function login(email, password, role) {
    const res = await fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password, role }),
      credentials: 'include'
    });
    if (!res.ok) {
      const err = await res.json();
      throw new Error(err.error || 'Login failed');
    }
    const user = await res.json();
    setUser(user);  // Save to localStorage + dispatch event
    return user;
  }

  async function signup(name, email, password, role) {
    const res = await fetch('/api/auth/signup', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name, email, password, role }),
      credentials: 'include'
    });
    if (!res.ok) {
      const err = await res.json();
      throw new Error(err.error || 'Signup failed');
    }
    const user = await res.json();
    setUser(user);
    return user;
  }

  function logout() {
    setUser(null);
    fetch('/api/auth/logout', { method: 'POST', credentials: 'include' }).catch(() => {});
    // Redirect to home after logout
    window.location.href = '/';
  }

  // FIX #1: Restore session from server on page load
  // Called automatically so even if localStorage is cleared, the Flask session restores the user
  async function restoreSession() {
    // Already have user in localStorage — no need to hit server
    if (getUser()) return getUser();

    try {
      const res = await fetch('/api/auth/me', { credentials: 'include' });
      if (res.ok) {
        const user = await res.json();
        setUser(user);
        return user;
      }
    } catch {
      // Server not reachable or no session — that's fine
    }
    return null;
  }

  return { getUser, setUser, login, signup, logout, restoreSession };
})();
