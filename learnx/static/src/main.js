// LearnX Entry Point
// Migrated from: src/main.tsx (React DOM render)
// Migrated to:   src/main.js  (documentation only)
//
// React's main.tsx bootstrapped the React app into <div id="root">.
// In the migrated version, Flask serves each HTML page directly.
// Each page includes its own <script> tags for the modules it needs.
//
// Page → Script loading order:
//   1. /src/constants.js        (FIELDS, COLORS, Icons)
//   2. /src/hooks/useAuth.js    (Auth module)
//   3. /src/hooks/useCourses.js (Courses module)
//   4. /src/components/Navbar.js
//   5. /src/services/geminiService.js
//   6. /src/components/Chatbot.js
//   7. /src/pages/<PageName>.js (page-specific logic)
//
// Each page JS file calls document.addEventListener('DOMContentLoaded', init)
// and handles its own auth guard + rendering.
