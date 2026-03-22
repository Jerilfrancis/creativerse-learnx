"""
LearnX Flask Backend
Migrated from: server.ts (Node.js/Express + JSON files)
Migrated to:   app.py    (Python/Flask + MySQL)
"""
 
# ── Load .env FIRST before anything else reads os.environ ──
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass
 
import os
import uuid
import json
import math
from flask import Flask, request, jsonify, session, send_from_directory
from flask_cors import CORS
import mysql.connector
import bcrypt
 
app = Flask(__name__, static_folder='static', static_url_path='')
app.secret_key = os.environ.get('SECRET_KEY', 'learnx-secret-key-change-in-production')
 
# FIX #1: Proper session configuration for login persistence
app.config['SESSION_COOKIE_SAMESITE'] = 'Lax'
app.config['SESSION_COOKIE_HTTPONLY'] = True
app.config['PERMANENT_SESSION_LIFETIME'] = 86400 * 7  # 7 days
 
CORS(app, supports_credentials=True, origins=['http://localhost:5000', 'http://127.0.0.1:5000'])
 
# ── DB Connection ──────────────────────────────────────────
def get_db():
    return mysql.connector.connect(
        host=os.environ.get('DB_HOST', 'localhost'),
        user=os.environ.get('DB_USER', 'root'),
        password="j1e2r3i4l5",
        database=os.environ.get('DB_NAME', 'learnx'),
        charset='utf8mb4'
    )
 
# ── Upload Dirs ────────────────────────────────────────────
for d in ['uploads/videos', 'uploads/notes', 'uploads/chunks']:
    os.makedirs(d, exist_ok=True)
 
ALLOWED_NOTE_EXTENSIONS = {'.pdf', '.ppt', '.pptx', '.doc', '.docx'}
 
# ── Frontend Routes ────────────────────────────────────────
 
@app.route('/')
def index():
    return send_from_directory('static', 'index.html')
 
@app.route('/home')
def student_home():
    return send_from_directory('static/src/pages', 'StudentHome.html')
 
@app.route('/dashboard')
def mentor_dashboard():
    return send_from_directory('static/src/pages', 'MentorDashboard.html')
 
@app.route('/course/<course_id>')
def course_view(course_id):
    return send_from_directory('static/src/pages', 'CourseView.html')
 
@app.route('/uploads/<path:filename>')
def serve_upload(filename):
    return send_from_directory('uploads', filename)
 
# ── Auth ───────────────────────────────────────────────────
 
@app.route('/api/auth/signup', methods=['POST'])
def signup():
    try:
        data = request.get_json()
        name     = (data.get('name') or '').strip()
        email    = (data.get('email') or '').strip().lower()
        password = (data.get('password') or '')
        role     = (data.get('role') or 'student')
 
        if not all([name, email, password]):
            return jsonify({'error': 'All fields are required'}), 400
        if role not in ('student', 'mentor'):
            return jsonify({'error': 'Invalid role'}), 400
 
        hashed  = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        user_id = str(uuid.uuid4())
 
        db = get_db(); cursor = db.cursor(dictionary=True)
        cursor.execute('SELECT id FROM users WHERE email = %s', (email,))
        if cursor.fetchone():
            cursor.close(); db.close()
            return jsonify({'error': 'User already exists'}), 400
 
        cursor.execute(
            'INSERT INTO users (id, name, email, password, role) VALUES (%s,%s,%s,%s,%s)',
            (user_id, name, email, hashed, role)
        )
        db.commit(); cursor.close(); db.close()
        user_data = {'id': user_id, 'name': name, 'email': email, 'role': role}
        session.permanent = True
        session['user'] = user_data
        return jsonify(user_data), 201
 
    except mysql.connector.IntegrityError:
        return jsonify({'error': 'User already exists'}), 400
    except Exception as e:
        print(f'Signup error: {e}')
        return jsonify({'error': 'Signup failed'}), 500
 
 
@app.route('/api/auth/login', methods=['POST'])
def login():
    try:
        data  = request.get_json()
        email = (data.get('email') or '').strip().lower()
        pw    = (data.get('password') or '')
        role  = (data.get('role') or 'student')
 
        db = get_db(); cursor = db.cursor(dictionary=True)
        cursor.execute('SELECT * FROM users WHERE email=%s AND role=%s', (email, role))
        user = cursor.fetchone(); cursor.close(); db.close()
 
        if not user or not bcrypt.checkpw(pw.encode('utf-8'), user['password'].encode('utf-8')):
            return jsonify({'error': 'Invalid credentials'}), 401
 
        user_data = {'id': user['id'], 'name': user['name'], 'email': user['email'], 'role': user['role']}
        session.permanent = True
        session['user'] = user_data
        return jsonify(user_data)
 
    except Exception as e:
        print(f'Login error: {e}')
        return jsonify({'error': 'Login failed'}), 500
 
 
@app.route('/api/auth/logout', methods=['POST'])
def logout():
    session.clear()
    return jsonify({'message': 'Logged out'})
 
 
@app.route('/api/auth/me', methods=['GET'])
def get_me():
    user = session.get('user')
    if user:
        return jsonify(user)
    return jsonify({'error': 'Not logged in'}), 401
 
 
# ── Courses ────────────────────────────────────────────────
@app.route('/api/get-courses', methods=['GET'])
def get_courses():
    try:
        db = get_db()
        cursor = db.cursor(dictionary=True)
 
        cursor.execute("SELECT * FROM courses ORDER BY created_at DESC")
        courses_data = cursor.fetchall()
 
        courses = []
 
        for course in courses_data:
            cursor.execute(
                "SELECT id, title, description, video_url, notes_url, sort_order FROM modules WHERE course_id=%s ORDER BY sort_order",
                (course['id'],)
            )
            modules_data = cursor.fetchall()
 
            modules = []
            for m in modules_data:
                modules.append({
                    "id": m['id'],
                    "title": m['title'],
                    "description": m['description'],
                    "videoUrl": m['video_url'] or "",
                    "notesUrl": m['notes_url'] or ""
                })
 
            cursor.execute(
                "SELECT questions, attempts_allowed FROM assignments WHERE course_id=%s",
                (course['id'],)
            )
            asgn = cursor.fetchone()
 
            assignment = None
            if asgn:
                q = asgn['questions']
                if isinstance(q, str):
                    q = json.loads(q)
                assignment = {
                    "questions": q,
                    "attemptsAllowed": asgn['attempts_allowed']
                }
 
            courses.append({
                "id": course['id'],
                "title": course['title'],
                "field": course['field'],
                "thumbnail": course['thumbnail'] or "",
                "mentorId": course['mentor_id'],
                "mentorName": course['mentor_name'],
                "enrolledCount": course['enrolled_count'],
                "createdAt": course['created_at'].isoformat() if course['created_at'] else "",
                "modules": modules,
                "assignment": assignment
            })
 
        cursor.close()
        db.close()
 
        return jsonify(courses)
 
    except Exception as e:
        print(f'Get courses error: {e}')
        return jsonify([])
 
 
@app.route('/api/courses', methods=['POST'])
def create_course():
    try:
        data       = request.get_json()
        course_id  = str(uuid.uuid4())
        title      = data.get('title','')
        field      = data.get('field','')
        thumbnail  = data.get('thumbnail', f'https://picsum.photos/seed/{course_id}/800/600')
        mentor_id  = data.get('mentorId','')
        mentor_name= data.get('mentorName','')
        mods       = data.get('modules', [])
 
        db = get_db()
        cursor = db.cursor()
 
        cursor.execute(
            'INSERT INTO courses (id,title,field,thumbnail,mentor_id,mentor_name,enrolled_count) VALUES (%s,%s,%s,%s,%s,%s,0)',
            (course_id, title, field, thumbnail, mentor_id, mentor_name)
        )
 
        for i, mod in enumerate(mods):
            cursor.execute(
                'INSERT INTO modules (id,course_id,title,description,video_url,notes_url,sort_order) VALUES (%s,%s,%s,%s,%s,%s,%s)',
                (str(uuid.uuid4()), course_id, mod.get('title',''), mod.get('description',''),
                 mod.get('videoUrl') or None, mod.get('notesUrl') or None, i)
            )
 
        frontend_assignment = data.get('assignment')
        questions = []
 
        if frontend_assignment and frontend_assignment.get('questions'):
            questions = frontend_assignment['questions']
        else:
            model = _get_gemini()
            if model:
                try:
                    prompt = f"""
Generate 5 multiple choice questions for this course:
 
{title} {field}
 
Return ONLY JSON array:
[
  {{
    "id": "q1",
    "question": "...",
    "options": ["A","B","C","D"],
    "answer": "A"
  }}
]
"""
                    resp = model.generate_content(prompt)
                    raw = resp.text.strip()
                    if raw.startswith("```"):
                        raw = raw.split("```")[1]
                        if raw.startswith("json"):
                            raw = raw[4:]
                    questions = json.loads(raw)
                except Exception as e:
                    print("AI generation failed:", e)
 
        if not questions:
            questions = [
                {
                    "id": "q1",
                    "question": f"What is the main topic of {title}?",
                    "options": ["Concept", "Tool", "Language", "Framework"],
                    "answer": "Concept"
                },
                {
                    "id": "q2",
                    "question": f"Which field does {title} belong to?",
                    "options": [field, "History", "Geography", "Art"],
                    "answer": field
                }
            ]
 
        cursor.execute(
            'INSERT INTO assignments (id,course_id,questions,attempts_allowed) VALUES (%s,%s,%s,%s)',
            (str(uuid.uuid4()), course_id, json.dumps(questions), 3)
        )
 
        db.commit()
        cursor.close()
        db.close()
 
        return jsonify({'id': course_id, 'message': 'Course created with assignment'}), 201
 
    except Exception as e:
        print(f'Create course error: {e}')
        return jsonify({'error': 'Failed to save course'}), 500
 
 
# ── Enroll / Progress ──────────────────────────────────────
 
@app.route('/api/enroll', methods=['POST'])
def enroll():
    try:
        data = request.get_json()
        uid  = data.get('userId'); cid = data.get('courseId')
        db   = get_db(); cursor = db.cursor()
        try:
            cursor.execute('INSERT INTO enrollments (id,user_id,course_id) VALUES (%s,%s,%s)', (str(uuid.uuid4()),uid,cid))
            cursor.execute('UPDATE courses SET enrolled_count=enrolled_count+1 WHERE id=%s', (cid,))
            db.commit()
        except mysql.connector.IntegrityError:
            pass
        cursor.close(); db.close()
        return jsonify({'message': 'Enrolled'})
    except Exception as e:
        return jsonify({'error': str(e)}), 500
 
 
@app.route('/api/progress', methods=['POST'])
def update_progress():
    try:
        data = request.get_json()
        db   = get_db(); cursor = db.cursor()
        try:
            cursor.execute(
                'INSERT INTO progress (id,user_id,course_id,module_id) VALUES (%s,%s,%s,%s)',
                (str(uuid.uuid4()), data['userId'], data['courseId'], data['moduleId'])
            )
            db.commit()
        except mysql.connector.IntegrityError:
            pass
        cursor.close(); db.close()
        return jsonify({'message': 'Progress updated'})
    except Exception as e:
        return jsonify({'error': str(e)}), 500
 
 
@app.route('/api/progress/<user_id>/<course_id>', methods=['GET'])
def get_progress(user_id, course_id):
    try:
        db = get_db(); cursor = db.cursor(dictionary=True)
        cursor.execute('SELECT module_id FROM progress WHERE user_id=%s AND course_id=%s', (user_id, course_id))
        completed = [r['module_id'] for r in cursor.fetchall()]
        cursor.close(); db.close()
        return jsonify({'completedModules': completed})
    except Exception as e:
        return jsonify({'error': str(e)}), 500
 
 
# ── File Uploads ───────────────────────────────────────────
 
@app.route('/api/upload/video', methods=['POST'])
def upload_video():
    if 'video' not in request.files:
        return jsonify({'error': 'No file'}), 400
    f = request.files['video']
    ext = os.path.splitext(f.filename)[1].lower()
    fn  = f'{uuid.uuid4()}{ext}'
    f.save(os.path.join('uploads','videos', fn))
    return jsonify({'url': f'/uploads/videos/{fn}'})
 
 
@app.route('/api/upload/notes', methods=['POST'])
def upload_notes():
    if 'notes' not in request.files:
        return jsonify({'error': 'No file'}), 400
    f   = request.files['notes']
    ext = os.path.splitext(f.filename)[1].lower()
    if ext not in ALLOWED_NOTE_EXTENSIONS:
        return jsonify({'error': 'Invalid file type'}), 400
    fn  = f'{uuid.uuid4()}{ext}'
    f.save(os.path.join('uploads','notes', fn))
    return jsonify({'url': f'/uploads/notes/{fn}'})
 
 
@app.route('/api/upload/chunk', methods=['POST'])
def upload_chunk():
    if 'chunk' not in request.files:
        return jsonify({'error': 'No chunk'}), 400
    chunk      = request.files['chunk']
    upload_id  = request.form.get('uploadId','')
    chunk_idx  = request.form.get('chunkIndex','0')
    chunk_dir  = os.path.join('uploads','chunks', upload_id)
    os.makedirs(chunk_dir, exist_ok=True)
    chunk.save(os.path.join(chunk_dir, f'chunk-{chunk_idx}'))
    return jsonify({'success': True})
 
 
@app.route('/api/upload/complete', methods=['POST'])
def complete_upload():
    try:
        data         = request.get_json()
        upload_id    = data['uploadId']
        file_name    = data.get('fileName','file')
        file_type    = data.get('type','video')
        total_chunks = int(data.get('totalChunks', 1))
        dest_dir     = 'uploads/videos' if file_type == 'video' else 'uploads/notes'
        ext          = os.path.splitext(file_name)[1]
        final_fn     = f'{uuid.uuid4()}{ext}'
        final_path   = os.path.join(dest_dir, final_fn)
        chunk_dir    = os.path.join('uploads','chunks', upload_id)
        with open(final_path, 'wb') as out:
            for i in range(total_chunks):
                cp = os.path.join(chunk_dir, f'chunk-{i}')
                with open(cp, 'rb') as cf: out.write(cf.read())
                os.remove(cp)
        try: os.rmdir(chunk_dir)
        except: pass
        return jsonify({'url': f'/{dest_dir}/{final_fn}'})
    except Exception as e:
        print(f'Complete upload error: {e}')
        return jsonify({'error': 'Merge failed'}), 500
 
 
@app.route('/api/mentor/courses/<mentor_id>', methods=['GET'])
def get_mentor_courses(mentor_id):
    try:
        db = get_db()
        cursor = db.cursor(dictionary=True)
        cursor.execute(
            'SELECT id, title, field, enrolled_count, created_at FROM courses WHERE mentor_id=%s ORDER BY created_at DESC',
            (mentor_id,)
        )
        courses = cursor.fetchall()
        for c in courses:
            if c['created_at']:
                c['created_at'] = c['created_at'].isoformat()
            c['enrolledCount'] = c.pop('enrolled_count')
        cursor.close(); db.close()
        return jsonify(courses)
    except Exception as e:
        return jsonify({'error': str(e)}), 500
 
 
# ────────────────────────────────────────────────────────────
# AI ENDPOINTS  (Gemini via google-generativeai)
# ────────────────────────────────────────────────────────────
 
def _get_gemini():
    """Return an AI client — tries Groq first, falls back to Gemini."""
    
    # Try Groq first (faster, more generous free tier)
    groq_key = os.environ.get('GROQ_API_KEY', '').strip()
    if groq_key:
        try:
            from groq import Groq
            client = Groq(api_key=groq_key)
            # Wrap in a compatible interface
            class GroqModel:
                def __init__(self, client):
                    self.client = client
                def generate_content(self, prompt):
                    response = self.client.chat.completions.create(
                        model="llama-3.1-8b-instant",
                        messages=[{"role": "user", "content": prompt}],
                        max_tokens=2048
                    )
                    class Result:
                        def __init__(self, text):
                            self.text = text
                    return Result(response.choices[0].message.content)
            print(f'[Groq] Model ready — key starts with: {groq_key[:8]}...')
            return GroqModel(client)
        except Exception as e:
            print(f'[Groq] Error: {e}')

    # Fall back to Gemini
    gemini_key = os.environ.get('GEMINI_API_KEY', '').strip()
    if gemini_key:
        try:
            import google.generativeai as genai
            genai.configure(api_key=gemini_key)
            model = genai.GenerativeModel('gemini-2.0-flash-lite')
            print(f'[Gemini] Model ready — key starts with: {gemini_key[:8]}...')
            return model
        except Exception as e:
            print(f'[Gemini] Error: {e}')

    print('[AI] No API key found')
    return None
 
 
@app.route('/api/ai/summarize', methods=['POST'])
def ai_summarize():
    data   = request.get_json() or {}
    text   = data.get('text', '')
    model  = _get_gemini()
    if not model:
        return jsonify({'summary': 'AI features require GEMINI_API_KEY in your .env file.'})
    try:
        resp = model.generate_content(
            f'Summarize the following course module description in 3-4 clear sentences for a student:\n\n{text}'
        )
        return jsonify({'summary': resp.text})
    except Exception as e:
        print(f'Summarize error: {e}')
        return jsonify({'error': str(e)}), 500
 
 
@app.route('/api/ai/code-help', methods=['POST'])
def ai_code_help():
    data     = request.get_json() or {}
    code     = data.get('code', '')
    question = data.get('question', '')
    model    = _get_gemini()
    if not model:
        return jsonify({'help': 'AI features require GEMINI_API_KEY in your .env file.'})
    prompt = f'A student has the following question about their code:\n\nQuestion: {question}\n\nCode:\n```\n{code}\n```\n\nProvide a clear, helpful explanation.'
    try:
        resp = model.generate_content(prompt)
        return jsonify({'help': resp.text})
    except Exception as e:
        print(f'Code help error: {e}')
        return jsonify({'error': str(e)}), 500
 
 
@app.route('/api/ai/generate-mcqs', methods=['POST'])
def ai_generate_mcqs():
    data          = request.get_json() or {}
    content       = data.get('content', '')
    num_questions = int(data.get('numQuestions', 3))
 
    model = _get_gemini()
    if not model:
        return jsonify({'error': 'GEMINI_API_KEY not set in .env file', 'questions': []}), 400
 
    prompt = f"""Generate {num_questions} multiple-choice questions based on this content:
 
{content}
 
Return ONLY a valid JSON array. No markdown, no explanation, no backticks.
Each item must have exactly these keys:
- "id": a short unique string like "q1"
- "question": the question text
- "options": array of exactly 4 answer strings
- "answer": the correct answer string (must exactly match one of the options)
 
Example:
[{{"id":"q1","question":"What is X?","options":["A","B","C","D"],"answer":"B"}}]"""
 
    try:
        resp = model.generate_content(prompt)
        raw  = resp.text.strip()
 
        # Strip markdown fences if Gemini adds them
        if raw.startswith('```'):
            raw = raw.split('```')[1]
            if raw.startswith('json'):
                raw = raw[4:]
        raw = raw.strip()
 
        questions = json.loads(raw)
        print(f'[Gemini] Generated {len(questions)} MCQs successfully')
        return jsonify({'questions': questions})
 
    except json.JSONDecodeError as e:
        print(f'[Gemini] JSON parse error: {e}')
        print(f'[Gemini] Raw response was: {raw[:200]}')
        return jsonify({'error': 'AI returned invalid JSON. Try again.', 'questions': []}), 500
    except Exception as e:
        print(f'[Gemini] MCQ generation error: {e}')
        return jsonify({'error': str(e), 'questions': []}), 500
 
 
@app.route('/api/ai/chat', methods=['POST'])
def ai_chat():
    data          = request.get_json() or {}
    messages      = data.get('messages', [])
    system_prompt = data.get('systemPrompt', 'You are a helpful AI tutor for LearnX.')
    model         = _get_gemini()
    if not model:
        return jsonify({'reply': 'AI chat requires GEMINI_API_KEY in your .env file. Add it to get started!'})
 
    history = '\n'.join(
        f"{'User' if m['role']=='user' else 'Assistant'}: {m['content']}"
        for m in messages[-10:]
    )
    prompt = f"{system_prompt}\n\nConversation:\n{history}\n\nAssistant:"
    try:
        resp = model.generate_content(prompt)
        return jsonify({'reply': resp.text})
    except Exception as e:
        print(f'Chat error: {e}')
        return jsonify({'error': str(e)}), 500
 
 
@app.route('/api/auto-generate-assignment', methods=['POST'])
def auto_generate_assignment():
    try:
        data      = request.get_json() or {}
        course_id = data.get('courseId')
        content   = data.get('content', '')
        model     = _get_gemini()
 
        if not model:
            return jsonify({'error': 'Gemini API key missing'}), 400
 
        prompt = f"""
Generate 5 multiple choice questions from this course content:
 
{content}
 
Return ONLY JSON array:
[
  {{
    "id": "q1",
    "question": "...",
    "options": ["A","B","C","D"],
    "answer": "A"
  }}
]
"""
        resp      = model.generate_content(prompt)
        raw       = resp.text.strip()
        if raw.startswith("```"):
            raw = raw.split("```")[1]
            if raw.startswith("json"):
                raw = raw[4:]
 
        questions = json.loads(raw)
        db        = get_db()
        cursor    = db.cursor()
 
        cursor.execute("SELECT id FROM assignments WHERE course_id=%s", (course_id,))
        existing = cursor.fetchone()
 
        if existing:
            cursor.execute(
                "UPDATE assignments SET questions=%s WHERE course_id=%s",
                (json.dumps(questions), course_id)
            )
        else:
            cursor.execute(
                "INSERT INTO assignments (id, course_id, questions, attempts_allowed) VALUES (%s,%s,%s,%s)",
                (str(uuid.uuid4()), course_id, json.dumps(questions), 3)
            )
 
        db.commit()
        cursor.close()
        db.close()
        return jsonify({"message": "Assignment generated successfully"})
 
    except Exception as e:
        print("Auto assignment error:", e)
        return jsonify({"error": str(e)}), 500
 
 
# ── Main ───────────────────────────────────────────────────
 
if __name__ == '__main__':
    port  = int(os.environ.get('PORT', 5000))
    debug = os.environ.get('FLASK_DEBUG', 'true').lower() == 'true'
    app.run(host='0.0.0.0', port=port, debug=debug)