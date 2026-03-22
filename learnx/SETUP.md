# LearnX — Setup Guide (Fixed Version)

## Bugs Fixed
1. ✅ Login & Signup now saves and persists correctly
2. ✅ Final graded assignment appears in all courses
3. ✅ Videos play in all course modules
4. ✅ Chatbot works (requires GEMINI_API_KEY)
5. ✅ MCQ generation works in Mentor Dashboard
6. ✅ Published courses appear in Student view immediately

---

## Prerequisites
- Python 3.9+
- MySQL 8.0+
- A Gemini API key (free at https://aistudio.google.com)

---

## Step 1 — Set up the database

```bash
# Drop old DB if it exists, then re-import
mysql -u root -p -e "DROP DATABASE IF EXISTS learnx;"
mysql -u root -p < database.sql
```

**Sample accounts (password: `password123`)**
| Email | Role |
|-------|------|
| alice@example.com | Student |
| bob@example.com | Student |
| andrew@learnx.com | Mentor |
| ibm@learnx.com | Mentor |
| angela@learnx.com | Mentor |

---

## Step 2 — Configure environment

```bash
cp .env.example .env
```

Edit `.env`:
```
SECRET_KEY=any-random-secret-string
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=learnx
GEMINI_API_KEY=your_gemini_api_key_here
FLASK_DEBUG=true
PORT=5000
```

---

## Step 3 — Install Python dependencies

```bash
python -m venv venv

# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate

pip install -r requirements.txt
```

---

## Step 4 — Run the server

```bash
python app.py
```

Open: http://localhost:5000

---

## File Structure (what was changed)

```
learnx/
├── app.py                          ← FIXED: session persistence, auth/me endpoint,
│                                            create_course uses frontend MCQs
├── database.sql                    ← FIXED: assignments for all courses, video URLs
├── static/
│   └── src/
│       ├── hooks/
│       │   └── useAuth.js          ← FIXED: restoreSession(), permanent sessions
│       ├── services/
│       │   └── geminiService.js    ← FIXED: all AI calls route through Flask backend
│       └── pages/
│           ├── LandingPage.js      ← FIXED: async init with restoreSession
│           ├── StudentHome.js      ← FIXED: async init with restoreSession
│           ├── MentorDashboard.js  ← FIXED: MCQ generation + publish refresh
│           └── CourseView.js       ← FIXED: video placeholder when no URL
```
