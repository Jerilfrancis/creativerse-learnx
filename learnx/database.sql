-- ============================================================
-- LearnX MySQL Database — FULL SETUP
-- 6 Fields | 30 Courses | 90 Modules | 30 Assignments
-- ============================================================
-- Run each block below in MySQL Command Line Client
-- ============================================================

CREATE DATABASE IF NOT EXISTS learnx CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE learnx;

-- ── TABLES ─────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('student','mentor') NOT NULL DEFAULT 'student',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS courses (
    id VARCHAR(36) PRIMARY KEY,
    title VARCHAR(500) NOT NULL,
    description TEXT,
    field VARCHAR(255) NOT NULL,
    thumbnail VARCHAR(500),
    mentor_id VARCHAR(36) NOT NULL,
    mentor_name VARCHAR(255) NOT NULL,
    enrolled_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (mentor_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS modules (
    id VARCHAR(36) PRIMARY KEY,
    course_id VARCHAR(36) NOT NULL,
    title VARCHAR(500) NOT NULL,
    description TEXT,
    video_url VARCHAR(500),
    notes_url VARCHAR(500),
    sort_order INT DEFAULT 0,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS enrollments (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    course_id VARCHAR(36) NOT NULL,
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_enrollment (user_id, course_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS progress (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    course_id VARCHAR(36) NOT NULL,
    module_id VARCHAR(36) NOT NULL,
    completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_progress (user_id, module_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS assignments (
    id VARCHAR(36) PRIMARY KEY,
    course_id VARCHAR(36) NOT NULL UNIQUE,
    questions JSON NOT NULL,
    attempts_allowed INT DEFAULT 3,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

-- ── USERS ──────────────────────────────────────────────────
-- All passwords = password123 (bcrypt hashed)

INSERT IGNORE INTO users (id, name, email, password, role) VALUES
('mentor-001', 'Andrew Ng',        'andrew@learnx.com',  '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('mentor-002', 'IBM Expert',       'ibm@learnx.com',     '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('mentor-003', 'Dr. Angela Yu',    'angela@learnx.com',  '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('mentor-004', 'Google Expert',    'google@learnx.com',  '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('mentor-005', 'Meta Expert',      'meta@learnx.com',    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('mentor-006', 'Microsoft Expert', 'microsoft@learnx.com','$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy','mentor'),
('mentor-007', 'AWS Expert',       'aws@learnx.com',     '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('mentor-008', 'Energy Expert',    'energy@learnx.com',  '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'mentor'),
('student-001', 'Alice Johnson',   'alice@example.com',  '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'student'),
('student-002', 'Bob Smith',       'bob@example.com',    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj5vWjdWc0Iy', 'student');

-- ── COURSES ────────────────────────────────────────────────

INSERT IGNORE INTO courses (id, title, field, thumbnail, mentor_id, mentor_name, enrolled_count) VALUES

-- Field 1: Artificial Intelligence & Machine Learning
('ai-1', 'Machine Learning Specialization (Stanford / DeepLearning.AI)',          'Artificial Intelligence & Machine Learning', 'https://picsum.photos/seed/ai-ml-1/800/600', 'mentor-001', 'Andrew Ng',     1500),
('ai-2', 'AI Engineering Professional Certificate (IBM)',                          'Artificial Intelligence & Machine Learning', 'https://picsum.photos/seed/ai-ml-2/800/600', 'mentor-002', 'IBM Expert',    800),
('ai-3', 'Google AI Essentials (Google)',                                          'Artificial Intelligence & Machine Learning', 'https://picsum.photos/seed/ai-ml-3/800/600', 'mentor-004', 'Google Expert', 2200),
('ai-4', 'Deep Learning Specialization (DeepLearning.AI)',                        'Artificial Intelligence & Machine Learning', 'https://picsum.photos/seed/ai-ml-4/800/600', 'mentor-001', 'Andrew Ng',     1800),
('ai-5', 'MicroMasters Program in Artificial Intelligence (edX / Columbia)',       'Artificial Intelligence & Machine Learning', 'https://picsum.photos/seed/ai-ml-5/800/600', 'mentor-002', 'IBM Expert',    650),

-- Field 2: Full Stack Development
('fs-1', 'IBM Full Stack Software Developer Professional Certificate (IBM)',       'Full Stack Development', 'https://picsum.photos/seed/fs-1/800/600', 'mentor-002', 'IBM Expert',     950),
('fs-2', 'Full Stack Web Development with React Specialization (HKU / Coursera)', 'Full Stack Development', 'https://picsum.photos/seed/fs-2/800/600', 'mentor-005', 'Meta Expert',    720),
('fs-3', 'Meta Front-End & Back-End Developer Professional Certificates (Meta)',   'Full Stack Development', 'https://picsum.photos/seed/fs-3/800/600', 'mentor-005', 'Meta Expert',    3100),
('fs-4', 'The Complete 2024 Web Development Bootcamp (Dr. Angela Yu / Udemy)',    'Full Stack Development', 'https://picsum.photos/seed/fs-4/800/600', 'mentor-003', 'Dr. Angela Yu',  5000),
('fs-5', 'Post Graduate Program in Full Stack Web Development (Caltech)',          'Full Stack Development', 'https://picsum.photos/seed/fs-5/800/600', 'mentor-002', 'IBM Expert',     410),

-- Field 3: Cybersecurity
('cy-1', 'Certified Ethical Hacker (CEH) (EC-Council)',                           'Cybersecurity', 'https://picsum.photos/seed/cy-1/800/600', 'mentor-002', 'IBM Expert',    600),
('cy-2', 'CompTIA Security+ (CompTIA)',                                            'Cybersecurity', 'https://picsum.photos/seed/cy-2/800/600', 'mentor-006', 'Microsoft Expert', 1400),
('cy-3', 'Google Cybersecurity Professional Certificate (Google)',                 'Cybersecurity', 'https://picsum.photos/seed/cy-3/800/600', 'mentor-004', 'Google Expert', 1900),
('cy-4', 'Certified Information Systems Security Professional (CISSP) (ISC2)',    'Cybersecurity', 'https://picsum.photos/seed/cy-4/800/600', 'mentor-002', 'IBM Expert',    530),
('cy-5', 'Offensive Security Certified Professional (OSCP) (OffSec)',             'Cybersecurity', 'https://picsum.photos/seed/cy-5/800/600', 'mentor-002', 'IBM Expert',    290),

-- Field 4: Data Science & Analytics
('ds-1', 'Google Data Analytics Professional Certificate (Google)',               'Data Science & Analytics', 'https://picsum.photos/seed/ds-1/800/600', 'mentor-004', 'Google Expert', 3200),
('ds-2', 'IBM Data Science Professional Certificate (IBM)',                       'Data Science & Analytics', 'https://picsum.photos/seed/ds-2/800/600', 'mentor-002', 'IBM Expert',    1100),
('ds-3', 'Microsoft Certified: Power BI Data Analyst Associate (Microsoft)',      'Data Science & Analytics', 'https://picsum.photos/seed/ds-3/800/600', 'mentor-006', 'Microsoft Expert', 870),
('ds-4', 'Data Science Specialization (Johns Hopkins / Coursera)',                'Data Science & Analytics', 'https://picsum.photos/seed/ds-4/800/600', 'mentor-001', 'Andrew Ng',     740),
('ds-5', 'Tableau Desktop Specialist (Tableau)',                                  'Data Science & Analytics', 'https://picsum.photos/seed/ds-5/800/600', 'mentor-003', 'Dr. Angela Yu',  490),

-- Field 5: Cloud Computing & DevOps
('cc-1', 'AWS Certified Solutions Architect – Associate (Amazon)',                'Cloud Computing & DevOps', 'https://picsum.photos/seed/cc-1/800/600', 'mentor-007', 'AWS Expert',       900),
('cc-2', 'Microsoft Certified: Azure Solutions Architect Expert (Microsoft)',     'Cloud Computing & DevOps', 'https://picsum.photos/seed/cc-2/800/600', 'mentor-006', 'Microsoft Expert', 760),
('cc-3', 'Certified Kubernetes Administrator (CKA) (Linux Foundation)',           'Cloud Computing & DevOps', 'https://picsum.photos/seed/cc-3/800/600', 'mentor-002', 'IBM Expert',       430),
('cc-4', 'Google Professional Cloud Architect (Google Cloud)',                    'Cloud Computing & DevOps', 'https://picsum.photos/seed/cc-4/800/600', 'mentor-004', 'Google Expert',    610),
('cc-5', 'HashiCorp Certified: Terraform Associate (HashiCorp)',                  'Cloud Computing & DevOps', 'https://picsum.photos/seed/cc-5/800/600', 'mentor-002', 'IBM Expert',       380),

-- Field 6: Renewable Energy & Sustainability
('re-1', 'Renewable Energy Specialization (University of Colorado / Coursera)',   'Renewable Energy & Sustainability', 'https://picsum.photos/seed/re-1/800/600', 'mentor-008', 'Energy Expert', 520),
('re-2', 'LEED Green Associate (USGBC)',                                          'Renewable Energy & Sustainability', 'https://picsum.photos/seed/re-2/800/600', 'mentor-008', 'Energy Expert', 310),
('re-3', 'Sustainability Excellence Associate (SEA) (ISSP)',                      'Renewable Energy & Sustainability', 'https://picsum.photos/seed/re-3/800/600', 'mentor-008', 'Energy Expert', 180),
('re-4', 'GRI Professional Certification (Global Reporting Initiative)',          'Renewable Energy & Sustainability', 'https://picsum.photos/seed/re-4/800/600', 'mentor-008', 'Energy Expert', 240),
('re-5', 'Solar PV Installation Professional (PVIP) (NABCEP)',                   'Renewable Energy & Sustainability', 'https://picsum.photos/seed/re-5/800/600', 'mentor-008', 'Energy Expert', 160);

-- ── MODULES (3 per course = 90 total) ──────────────────────
-- All use a working public sample video

INSERT IGNORE INTO modules (id, course_id, title, description, video_url, sort_order) VALUES

-- ai-1: Machine Learning Specialization
('ai1-m1','ai-1','Supervised Machine Learning','Regression, classification, and gradient descent fundamentals','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ai1-m2','ai-1','Advanced Learning Algorithms','Neural networks, decision trees, and ensemble methods','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ai1-m3','ai-1','Unsupervised & Reinforcement Learning','Clustering, anomaly detection, and RL basics','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ai-2: AI Engineering Certificate IBM
('ai2-m1','ai-2','Machine Learning with Python','scikit-learn, pipelines, and model evaluation','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ai2-m2','ai-2','Deep Learning Fundamentals','Keras, PyTorch, CNNs and RNNs','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ai2-m3','ai-2','Generative AI & LLMs','Prompt engineering, fine-tuning, and RAG pipelines','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ai-3: Google AI Essentials
('ai3-m1','ai-3','Introduction to AI Concepts','What AI is, how it works, and real-world applications','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ai3-m2','ai-3','Using AI Tools Responsibly','Bias, fairness, transparency, and ethical AI','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ai3-m3','ai-3','AI in the Workplace','Practical use cases: writing, coding, data, productivity','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ai-4: Deep Learning Specialization
('ai4-m1','ai-4','Neural Networks & Deep Learning','Backpropagation, activation functions, hyperparameters','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ai4-m2','ai-4','Convolutional Neural Networks','Image recognition, object detection, face recognition','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ai4-m3','ai-4','Sequence Models (NLP & Audio)','RNNs, LSTMs, transformers, and speech recognition','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ai-5: MicroMasters AI Columbia
('ai5-m1','ai-5','Foundations of AI & Search','State spaces, BFS, DFS, A* search, constraint satisfaction','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ai5-m2','ai-5','Probabilistic Reasoning','Bayesian networks, hidden Markov models, inference','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ai5-m3','ai-5','Machine Learning for AI','Supervised, unsupervised, reinforcement learning theory','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- fs-1: IBM Full Stack
('fs1-m1','fs-1','Cloud Native Foundations','Docker, Kubernetes, CI/CD pipelines','https://www.w3schools.com/html/mov_bbb.mp4',1),
('fs1-m2','fs-1','Back-End with Node.js & Express','REST APIs, authentication, databases','https://www.w3schools.com/html/mov_bbb.mp4',2),
('fs1-m3','fs-1','React Front-End Development','Components, hooks, Redux, and deployment','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- fs-2: HKU Full Stack React
('fs2-m1','fs-2','Bootstrap & React Basics','Responsive design, JSX, props, and state','https://www.w3schools.com/html/mov_bbb.mp4',1),
('fs2-m2','fs-2','React Native & Redux','Mobile apps, Redux state management','https://www.w3schools.com/html/mov_bbb.mp4',2),
('fs2-m3','fs-2','Node, Express & MongoDB','RESTful APIs, Mongoose ODM, authentication','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- fs-3: Meta Front & Back End
('fs3-m1','fs-3','Meta Front-End Essentials','HTML, CSS, JavaScript, React from Meta','https://www.w3schools.com/html/mov_bbb.mp4',1),
('fs3-m2','fs-3','Meta Back-End Essentials','Python, Django, REST APIs, databases','https://www.w3schools.com/html/mov_bbb.mp4',2),
('fs3-m3','fs-3','Portfolio & Coding Interview Prep','Capstone project and technical interview skills','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- fs-4: Angela Yu Bootcamp
('fs4-m1','fs-4','Web Foundations: HTML, CSS & JS','Build websites from scratch with modern techniques','https://www.w3schools.com/html/mov_bbb.mp4',1),
('fs4-m2','fs-4','Backend: Node.js, Express & SQL','Server-side logic, databases, authentication','https://www.w3schools.com/html/mov_bbb.mp4',2),
('fs4-m3','fs-4','React & Full-Stack Projects','Full-stack apps, deployment, portfolio projects','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- fs-5: Caltech Full Stack
('fs5-m1','fs-5','Java & Spring Boot Back-End','Enterprise Java, Spring REST, JPA, security','https://www.w3schools.com/html/mov_bbb.mp4',1),
('fs5-m2','fs-5','Angular Front-End Development','Components, routing, services, RxJS','https://www.w3schools.com/html/mov_bbb.mp4',2),
('fs5-m3','fs-5','DevOps & Cloud Deployment','AWS, Docker, Jenkins, capstone project','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cy-1: CEH
('cy1-m1','cy-1','Ethical Hacking Fundamentals','Phases of hacking, footprinting, reconnaissance','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cy1-m2','cy-1','Network & Web App Attacks','Scanning, enumeration, SQL injection, XSS','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cy1-m3','cy-1','Cryptography & Countermeasures','Encryption, PKI, IDS/IPS evasion, reporting','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cy-2: CompTIA Security+
('cy2-m1','cy-2','Threats, Attacks & Vulnerabilities','Malware types, social engineering, vulnerability scanning','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cy2-m2','cy-2','Architecture & Implementation','Network security, cloud security, PKI','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cy2-m3','cy-2','Operations & Incident Response','Incident response, digital forensics, compliance','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cy-3: Google Cybersecurity
('cy3-m1','cy-3','Foundations of Cybersecurity','Core concepts, security domains, tools','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cy3-m2','cy-3','Linux & SQL for Security','Command line, SQL queries, log analysis','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cy3-m3','cy-3','Detection & Response with Python','SIEM, automation, Python security scripting','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cy-4: CISSP
('cy4-m1','cy-4','Security & Risk Management','Risk frameworks, policies, compliance, BCP','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cy4-m2','cy-4','Asset & Identity Security','Data classification, IAM, access control models','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cy4-m3','cy-4','Network & Software Security','Secure network design, SDLC, cryptography','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cy-5: OSCP
('cy5-m1','cy-5','Penetration Testing Methodology','Lab setup, Kali Linux, active recon techniques','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cy5-m2','cy-5','Exploitation Techniques','Buffer overflows, web exploits, privilege escalation','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cy5-m3','cy-5','Active Directory & Reporting','AD attacks, lateral movement, professional reporting','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ds-1: Google Data Analytics
('ds1-m1','ds-1','Foundations of Data Analytics','Data types, spreadsheets, data lifecycle','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ds1-m2','ds-1','SQL & Data Visualization','BigQuery SQL, Tableau, data storytelling','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ds1-m3','ds-1','R Programming & Capstone','tidyverse, ggplot2, capstone case study','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ds-2: IBM Data Science
('ds2-m1','ds-2','Python for Data Science','NumPy, Pandas, data wrangling','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ds2-m2','ds-2','Machine Learning with Python','Regression, classification, clustering','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ds2-m3','ds-2','Data Visualization & Capstone','Matplotlib, Seaborn, Folium, final project','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ds-3: Power BI
('ds3-m1','ds-3','Power BI Fundamentals','Data import, Power Query, data modeling','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ds3-m2','ds-3','DAX & Advanced Analytics','Calculated columns, measures, time intelligence','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ds3-m3','ds-3','Dashboard Design & Publishing','Report design, Power BI service, sharing','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ds-4: Johns Hopkins Data Science
('ds4-m1','ds-4','R Programming & Statistical Inference','R basics, probability, hypothesis testing','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ds4-m2','ds-4','Regression Models & Machine Learning','Linear/logistic regression, random forests','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ds4-m3','ds-4','Reproducible Research & Capstone','R Markdown, GitHub, final data product','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- ds-5: Tableau
('ds5-m1','ds-5','Tableau Interface & Data Connections','Connect to data sources, basic charts','https://www.w3schools.com/html/mov_bbb.mp4',1),
('ds5-m2','ds-5','Calculations & Level of Detail','LOD expressions, table calculations, parameters','https://www.w3schools.com/html/mov_bbb.mp4',2),
('ds5-m3','ds-5','Dashboards & Storytelling','Dashboard layout, interactivity, published stories','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cc-1: AWS Solutions Architect
('cc1-m1','cc-1','AWS Core Services','EC2, S3, VPC, IAM, RDS foundations','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cc1-m2','cc-1','High Availability & Scaling','Auto Scaling, ELB, Route 53, CloudFront','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cc1-m3','cc-1','Serverless & Security','Lambda, API Gateway, KMS, CloudTrail, exam prep','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cc-2: Azure Solutions Architect
('cc2-m1','cc-2','Azure Infrastructure','Virtual machines, storage, networking, Azure AD','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cc2-m2','cc-2','Azure App Services & Databases','App Service, Azure SQL, Cosmos DB, caching','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cc2-m3','cc-2','Azure Security & Governance','Azure Policy, RBAC, Key Vault, Monitor','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cc-3: CKA Kubernetes
('cc3-m1','cc-3','Kubernetes Architecture','Pods, nodes, clusters, kubectl, namespaces','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cc3-m2','cc-3','Workloads & Networking','Deployments, services, ingress, network policies','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cc3-m3','cc-3','Storage, Security & Troubleshooting','PersistentVolumes, RBAC, CKA exam tips','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cc-4: Google Cloud Architect
('cc4-m1','cc-4','GCP Foundations','Compute Engine, Cloud Storage, VPC, IAM','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cc4-m2','cc-4','Managed Services & Data','GKE, Cloud SQL, BigQuery, Pub/Sub','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cc4-m3','cc-4','Architecture Design & Security','Hybrid networking, Cloud Armor, cost optimization','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- cc-5: Terraform
('cc5-m1','cc-5','Terraform Basics','HCL syntax, providers, resources, state files','https://www.w3schools.com/html/mov_bbb.mp4',1),
('cc5-m2','cc-5','Modules & Remote State','Reusable modules, Terraform Cloud, workspaces','https://www.w3schools.com/html/mov_bbb.mp4',2),
('cc5-m3','cc-5','Advanced Terraform & CI/CD','Provisioners, loops, conditionals, Terragrunt','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- re-1: Renewable Energy Specialization
('re1-m1','re-1','Solar Energy Fundamentals','Photovoltaic systems, panel types, installation','https://www.w3schools.com/html/mov_bbb.mp4',1),
('re1-m2','re-1','Wind & Hydro Power','Turbine types, wind resource assessment, hydro basics','https://www.w3schools.com/html/mov_bbb.mp4',2),
('re1-m3','re-1','Energy Storage & Grid Integration','Batteries, smart grids, policy and economics','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- re-2: LEED Green Associate
('re2-m1','re-2','LEED Rating Systems Overview','Credit categories, certification levels, process','https://www.w3schools.com/html/mov_bbb.mp4',1),
('re2-m2','re-2','Sustainable Sites & Water Efficiency','Site selection, stormwater, water reduction','https://www.w3schools.com/html/mov_bbb.mp4',2),
('re2-m3','re-2','Energy, Materials & IEQ','Energy optimization, recycled materials, indoor air quality','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- re-3: Sustainability Excellence Associate
('re3-m1','re-3','Sustainability Frameworks & Strategy','GRI, UN SDGs, ESG integration, stakeholders','https://www.w3schools.com/html/mov_bbb.mp4',1),
('re3-m2','re-3','Carbon Footprint & Measurement','Scope 1/2/3 emissions, LCA, carbon accounting','https://www.w3schools.com/html/mov_bbb.mp4',2),
('re3-m3','re-3','Sustainability Reporting & Leadership','Sustainability reports, change management, certification exam','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- re-4: GRI Professional
('re4-m1','re-4','GRI Standards Introduction','Universal, topic, and sector standards structure','https://www.w3schools.com/html/mov_bbb.mp4',1),
('re4-m2','re-4','Materiality & Stakeholder Engagement','Double materiality, identifying impacts, stakeholders','https://www.w3schools.com/html/mov_bbb.mp4',2),
('re4-m3','re-4','Applying GRI in Practice','Disclosure preparation, assurance, case studies','https://www.w3schools.com/html/mov_bbb.mp4',3),

-- re-5: NABCEP Solar PV
('re5-m1','re-5','Solar PV System Design','Site assessment, shading analysis, system sizing','https://www.w3schools.com/html/mov_bbb.mp4',1),
('re5-m2','re-5','Installation & Electrical Safety','Mounting, wiring, NEC codes, safety standards','https://www.w3schools.com/html/mov_bbb.mp4',2),
('re5-m3','re-5','Commissioning & Maintenance','System testing, troubleshooting, NABCEP exam prep','https://www.w3schools.com/html/mov_bbb.mp4',3);

-- ── ENROLLMENTS ────────────────────────────────────────────

INSERT IGNORE INTO enrollments (id, user_id, course_id) VALUES
('enr-1','student-001','ai-1'),
('enr-2','student-001','fs-4'),
('enr-3','student-001','ds-1'),
('enr-4','student-002','cy-1'),
('enr-5','student-002','cc-1'),
('enr-6','student-002','ai-3');

-- ── ASSIGNMENTS (MCQs for all 30 courses) ──────────────────

INSERT IGNORE INTO assignments (id, course_id, questions, attempts_allowed) VALUES

-- ai-1: Machine Learning Specialization
('asgn-ai-1','ai-1','[
{"id":"q1","question":"Which type of machine learning uses labeled training data?","options":["Supervised Learning","Unsupervised Learning","Reinforcement Learning","Semi-supervised Learning"],"answer":"Supervised Learning"},
{"id":"q2","question":"What is the purpose of gradient descent?","options":["To visualize data","To minimize the loss function","To clean data","To split the dataset"],"answer":"To minimize the loss function"},
{"id":"q3","question":"What does overfitting mean?","options":["Model is too simple","Model memorizes training data and fails on new data","Model ignores training data","Model has no parameters"],"answer":"Model memorizes training data and fails on new data"},
{"id":"q4","question":"Which technique reduces overfitting?","options":["Adding more layers","Increasing learning rate","Regularization (L1/L2)","Removing test data"],"answer":"Regularization (L1/L2)"},
{"id":"q5","question":"In logistic regression, what is the output range of the sigmoid function?","options":["0 to infinity","-1 to 1","0 to 1","-infinity to infinity"],"answer":"0 to 1"}
]',3),

-- ai-2: AI Engineering IBM
('asgn-ai-2','ai-2','[
{"id":"q1","question":"Which Python library is primarily used for traditional machine learning?","options":["TensorFlow","PyTorch","scikit-learn","OpenCV"],"answer":"scikit-learn"},
{"id":"q2","question":"What does LLM stand for?","options":["Linear Learning Model","Large Language Model","Layered Logic Machine","Low Latency Module"],"answer":"Large Language Model"},
{"id":"q3","question":"What is the purpose of a training pipeline?","options":["To deploy models","To automate data prep, training, and evaluation steps","To visualize data","To store model weights"],"answer":"To automate data prep, training, and evaluation steps"},
{"id":"q4","question":"Which technique is used to adapt a pre-trained model to a specific task?","options":["Batch normalization","Transfer learning / Fine-tuning","Data augmentation","Dropout"],"answer":"Transfer learning / Fine-tuning"},
{"id":"q5","question":"What is RAG in the context of generative AI?","options":["Random Access Generation","Retrieval-Augmented Generation","Recursive Attention Graph","Regularized Adversarial Generation"],"answer":"Retrieval-Augmented Generation"}
]',3),

-- ai-3: Google AI Essentials
('asgn-ai-3','ai-3','[
{"id":"q1","question":"What is artificial intelligence?","options":["A programming language","The simulation of human intelligence by machines","A type of database","A network protocol"],"answer":"The simulation of human intelligence by machines"},
{"id":"q2","question":"Which of the following is an example of AI bias?","options":["A model that runs slowly","A model that performs worse for certain demographic groups","A model that uses too much memory","A model trained on large datasets"],"answer":"A model that performs worse for certain demographic groups"},
{"id":"q3","question":"What does responsible AI primarily focus on?","options":["Building faster models","Ensuring fairness, transparency, and safety","Maximizing accuracy","Reducing training time"],"answer":"Ensuring fairness, transparency, and safety"},
{"id":"q4","question":"Which AI tool is commonly used for writing assistance?","options":["MySQL","Gemini / ChatGPT","Kubernetes","TensorFlow"],"answer":"Gemini / ChatGPT"},
{"id":"q5","question":"What is prompt engineering?","options":["Hardware design for AI chips","Crafting effective inputs to get better AI outputs","Training neural networks","Deploying models to production"],"answer":"Crafting effective inputs to get better AI outputs"}
]',3),

-- ai-4: Deep Learning Specialization
('asgn-ai-4','ai-4','[
{"id":"q1","question":"What is backpropagation used for in neural networks?","options":["Forward data pass","Calculating and propagating gradients to update weights","Data preprocessing","Model deployment"],"answer":"Calculating and propagating gradients to update weights"},
{"id":"q2","question":"Which activation function is most commonly used in hidden layers today?","options":["Sigmoid","Tanh","ReLU","Softmax"],"answer":"ReLU"},
{"id":"q3","question":"What type of neural network is best for image recognition?","options":["RNN","LSTM","CNN","GAN"],"answer":"CNN"},
{"id":"q4","question":"What is the vanishing gradient problem?","options":["Gradients become too large","Gradients shrink to near zero, slowing learning in deep networks","Loss function diverges","Weights are randomly reset"],"answer":"Gradients shrink to near zero, slowing learning in deep networks"},
{"id":"q5","question":"What architecture introduced the attention mechanism for NLP?","options":["AlexNet","ResNet","Transformer","LSTM"],"answer":"Transformer"}
]',3),

-- ai-5: MicroMasters AI Columbia
('asgn-ai-5','ai-5','[
{"id":"q1","question":"Which search algorithm guarantees the optimal path?","options":["BFS","DFS","Greedy Best-First","A*"],"answer":"A*"},
{"id":"q2","question":"What is a Bayesian network?","options":["A type of neural network","A probabilistic graphical model representing variables and dependencies","A search algorithm","A reinforcement learning method"],"answer":"A probabilistic graphical model representing variables and dependencies"},
{"id":"q3","question":"In reinforcement learning, what does the agent maximize?","options":["Loss","Cumulative reward","Data volume","Number of states"],"answer":"Cumulative reward"},
{"id":"q4","question":"What is constraint satisfaction?","options":["Finding a neural network architecture","Assigning values to variables while satisfying all constraints","Optimizing a loss function","Training a classifier"],"answer":"Assigning values to variables while satisfying all constraints"},
{"id":"q5","question":"What is a Hidden Markov Model used for?","options":["Image classification","Modelling sequences where states are not directly observable","Reinforcement learning","Clustering data"],"answer":"Modelling sequences where states are not directly observable"}
]',3),

-- fs-1: IBM Full Stack
('asgn-fs-1','fs-1','[
{"id":"q1","question":"What does Docker primarily provide?","options":["Virtual machines","Container-based process isolation","Cloud storage","Load balancing"],"answer":"Container-based process isolation"},
{"id":"q2","question":"Which tool orchestrates containers at scale?","options":["Git","Nginx","Kubernetes","Redis"],"answer":"Kubernetes"},
{"id":"q3","question":"Which HTTP method is used to create a new resource in a REST API?","options":["GET","PUT","DELETE","POST"],"answer":"POST"},
{"id":"q4","question":"What does CI/CD stand for?","options":["Code Integration / Code Deployment","Continuous Integration / Continuous Delivery","Certified Infrastructure / Cloud Delivery","Container Integration / Container Deployment"],"answer":"Continuous Integration / Continuous Delivery"},
{"id":"q5","question":"Which Node.js framework is most popular for building REST APIs?","options":["Django","Spring","Express","Laravel"],"answer":"Express"}
]',3),

-- fs-2: HKU React Specialization
('asgn-fs-2','fs-2','[
{"id":"q1","question":"In React, what is JSX?","options":["A JavaScript framework","A syntax extension allowing HTML-like code in JavaScript","A CSS preprocessor","A database query language"],"answer":"A syntax extension allowing HTML-like code in JavaScript"},
{"id":"q2","question":"What does Redux manage in a React application?","options":["Styling","Routing","Global application state","Database connections"],"answer":"Global application state"},
{"id":"q3","question":"Which hook replaces componentDidMount in React functional components?","options":["useState","useContext","useEffect","useReducer"],"answer":"useEffect"},
{"id":"q4","question":"What is React Native used for?","options":["Server-side rendering","Building mobile apps with React","Styling components","Managing databases"],"answer":"Building mobile apps with React"},
{"id":"q5","question":"In MongoDB, what is a document?","options":["A SQL table row","A JSON-like record stored in a collection","A schema definition","A stored procedure"],"answer":"A JSON-like record stored in a collection"}
]',3),

-- fs-3: Meta Front & Back End
('asgn-fs-3','fs-3','[
{"id":"q1","question":"Which Meta framework is used for server-side rendering of React apps?","options":["Angular","Next.js","Vue","Svelte"],"answer":"Next.js"},
{"id":"q2","question":"What is Django primarily used for?","options":["Mobile development","Machine learning","Python web backend development","Styling web pages"],"answer":"Python web backend development"},
{"id":"q3","question":"What does an API endpoint return?","options":["HTML pages","Executable files","Structured data (JSON/XML)","Database schemas"],"answer":"Structured data (JSON/XML)"},
{"id":"q4","question":"What is the purpose of version control (Git)?","options":["Database management","Track code changes and collaborate","UI design","Server monitoring"],"answer":"Track code changes and collaborate"},
{"id":"q5","question":"What does semantic HTML mean?","options":["Using HTML tags with meaningful names that describe content","Adding CSS to HTML","Compressing HTML files","Using JavaScript in HTML"],"answer":"Using HTML tags with meaningful names that describe content"}
]',3),

-- fs-4: Angela Yu Bootcamp
('asgn-fs-4','fs-4','[
{"id":"q1","question":"Which HTML tag includes an external JavaScript file?","options":["<js>","<script src=...>","<link>","<code>"],"answer":"<script src=...>"},
{"id":"q2","question":"What does CSS Flexbox primarily control?","options":["Typography","Layout and alignment of elements","Database queries","JavaScript behavior"],"answer":"Layout and alignment of elements"},
{"id":"q3","question":"What is Node.js?","options":["A browser","A JavaScript runtime for server-side development","A CSS framework","A database"],"answer":"A JavaScript runtime for server-side development"},
{"id":"q4","question":"Which command initializes a new Node.js project?","options":["node start","npm run","npm init","node create"],"answer":"npm init"},
{"id":"q5","question":"What is an SQL JOIN used for?","options":["Deleting records","Combining rows from two or more tables","Creating tables","Adding columns"],"answer":"Combining rows from two or more tables"}
]',3),

-- fs-5: Caltech Full Stack
('asgn-fs-5','fs-5','[
{"id":"q1","question":"What is Spring Boot used for?","options":["Front-end styling","Rapidly building Java-based backend applications","Mobile development","Data visualization"],"answer":"Rapidly building Java-based backend applications"},
{"id":"q2","question":"What does JPA stand for?","options":["Java Persistence API","JavaScript Processing Algorithm","Java Program Architecture","Just-in-time Processing API"],"answer":"Java Persistence API"},
{"id":"q3","question":"What is Angular primarily used for?","options":["Server-side scripting","Building dynamic single-page front-end applications","Database management","DevOps automation"],"answer":"Building dynamic single-page front-end applications"},
{"id":"q4","question":"What is RxJS used for in Angular?","options":["Styling","Handling asynchronous data streams with Observables","Server deployment","Unit testing"],"answer":"Handling asynchronous data streams with Observables"},
{"id":"q5","question":"In Jenkins, what is a pipeline?","options":["A database connection","An automated set of processes for building, testing, and deploying code","A network protocol","A front-end component"],"answer":"An automated set of processes for building, testing, and deploying code"}
]',3),

-- cy-1: CEH
('asgn-cy-1','cy-1','[
{"id":"q1","question":"What is the first phase of ethical hacking?","options":["Exploitation","Scanning","Reconnaissance","Reporting"],"answer":"Reconnaissance"},
{"id":"q2","question":"Which tool is widely used for network scanning and host discovery?","options":["Wireshark","Nmap","Metasploit","Burp Suite"],"answer":"Nmap"},
{"id":"q3","question":"What does SQL injection exploit?","options":["Weak passwords","Unsanitized database inputs","Browser cookies","Network firewalls"],"answer":"Unsanitized database inputs"},
{"id":"q4","question":"What is a man-in-the-middle (MITM) attack?","options":["Guessing passwords","Intercepting communication between two parties","Flooding a server","Planting malware in software"],"answer":"Intercepting communication between two parties"},
{"id":"q5","question":"What is the purpose of a penetration test report?","options":["To launch more attacks","To document findings, risks, and remediation recommendations","To delete vulnerabilities","To train the firewall"],"answer":"To document findings, risks, and remediation recommendations"}
]',3),

-- cy-2: CompTIA Security+
('asgn-cy-2','cy-2','[
{"id":"q1","question":"Which attack involves tricking users into revealing credentials?","options":["DDoS","Phishing","Ransomware","Buffer overflow"],"answer":"Phishing"},
{"id":"q2","question":"What does PKI stand for?","options":["Private Key Interface","Public Key Infrastructure","Protected Kernel Integration","Primary Key Index"],"answer":"Public Key Infrastructure"},
{"id":"q3","question":"What is the purpose of multi-factor authentication (MFA)?","options":["Encrypt data at rest","Require multiple verification steps to access accounts","Monitor network traffic","Block firewall rules"],"answer":"Require multiple verification steps to access accounts"},
{"id":"q4","question":"What type of malware encrypts victim files and demands payment?","options":["Spyware","Trojan","Ransomware","Adware"],"answer":"Ransomware"},
{"id":"q5","question":"Which framework guides incident response steps?","options":["ITIL","NIST SP 800-61","ISO 27001","PCI DSS"],"answer":"NIST SP 800-61"}
]',3),

-- cy-3: Google Cybersecurity
('asgn-cy-3','cy-3','[
{"id":"q1","question":"What is a SIEM system used for?","options":["Encrypting files","Collecting and analysing security event logs","Managing network cables","Creating user accounts"],"answer":"Collecting and analysing security event logs"},
{"id":"q2","question":"What does the CIA triad stand for in cybersecurity?","options":["Central Intelligence Agency","Confidentiality, Integrity, Availability","Certified Internet Architect","Control, Inspect, Audit"],"answer":"Confidentiality, Integrity, Availability"},
{"id":"q3","question":"Which Linux command lists running processes?","options":["ls","grep","ps","chmod"],"answer":"ps"},
{"id":"q4","question":"What is the purpose of a firewall?","options":["Speed up the network","Filter incoming and outgoing network traffic based on rules","Encrypt disk drives","Manage user passwords"],"answer":"Filter incoming and outgoing network traffic based on rules"},
{"id":"q5","question":"Which Python library is commonly used for network security scripting?","options":["pandas","matplotlib","scapy","flask"],"answer":"scapy"}
]',3),

-- cy-4: CISSP
('asgn-cy-4','cy-4','[
{"id":"q1","question":"What is the primary goal of risk management?","options":["Eliminate all risks","Identify, assess, and reduce risks to an acceptable level","Avoid all digital systems","Encrypt all data"],"answer":"Identify, assess, and reduce risks to an acceptable level"},
{"id":"q2","question":"What does BCP stand for in security?","options":["Binary Control Protocol","Business Continuity Plan","Backup Configuration Procedure","Baseline Compliance Policy"],"answer":"Business Continuity Plan"},
{"id":"q3","question":"Which access control model grants permissions based on job role?","options":["DAC","MAC","RBAC","ABAC"],"answer":"RBAC"},
{"id":"q4","question":"What is the Bell-LaPadula model designed to protect?","options":["Data integrity","Data confidentiality","Data availability","Data recoverability"],"answer":"Data confidentiality"},
{"id":"q5","question":"Which phase of the SDLC involves threat modelling?","options":["Testing","Maintenance","Requirements and Design","Deployment"],"answer":"Requirements and Design"}
]',3),

-- cy-5: OSCP
('asgn-cy-5','cy-5','[
{"id":"q1","question":"What is a buffer overflow vulnerability?","options":["Network congestion","Writing data beyond a buffer boundary to overwrite memory","A weak password","Incorrect firewall rules"],"answer":"Writing data beyond a buffer boundary to overwrite memory"},
{"id":"q2","question":"What does privilege escalation mean?","options":["Creating new user accounts","Gaining higher system permissions than originally granted","Changing network topology","Encrypting files"],"answer":"Gaining higher system permissions than originally granted"},
{"id":"q3","question":"Which tool is the de facto framework for exploitation?","options":["Nmap","Wireshark","Metasploit","Burp Suite"],"answer":"Metasploit"},
{"id":"q4","question":"What is lateral movement in a network attack?","options":["Moving network cables","Moving from one compromised system to others within the network","Rotating encryption keys","Changing firewall rules"],"answer":"Moving from one compromised system to others within the network"},
{"id":"q5","question":"What is an Active Directory domain controller responsible for?","options":["Hosting websites","Managing authentication and authorisation for domain users","Running database servers","Monitoring network traffic"],"answer":"Managing authentication and authorisation for domain users"}
]',3),

-- ds-1: Google Data Analytics
('asgn-ds-1','ds-1','[
{"id":"q1","question":"What is the data analysis process first step?","options":["Share","Analyze","Ask","Prepare"],"answer":"Ask"},
{"id":"q2","question":"Which SQL clause filters rows based on a condition?","options":["GROUP BY","ORDER BY","WHERE","HAVING"],"answer":"WHERE"},
{"id":"q3","question":"What does a pivot table do?","options":["Sorts data alphabetically","Summarizes and aggregates data from a larger table","Deletes duplicate rows","Encrypts spreadsheet data"],"answer":"Summarizes and aggregates data from a larger table"},
{"id":"q4","question":"Which Tableau chart type is best for showing trends over time?","options":["Pie chart","Treemap","Line chart","Scatter plot"],"answer":"Line chart"},
{"id":"q5","question":"What is data cleaning?","options":["Deleting all data","Identifying and fixing errors, duplicates, and inconsistencies in data","Encrypting data","Sorting data alphabetically"],"answer":"Identifying and fixing errors, duplicates, and inconsistencies in data"}
]',3),

-- ds-2: IBM Data Science
('asgn-ds-2','ds-2','[
{"id":"q1","question":"Which Python library is used for data manipulation and analysis?","options":["NumPy","Matplotlib","Pandas","Seaborn"],"answer":"Pandas"},
{"id":"q2","question":"What does EDA stand for?","options":["Extended Data Architecture","Exploratory Data Analysis","External Database Access","Efficient Data Aggregation"],"answer":"Exploratory Data Analysis"},
{"id":"q3","question":"Which chart best shows the distribution of a numerical variable?","options":["Bar chart","Pie chart","Histogram","Scatter plot"],"answer":"Histogram"},
{"id":"q4","question":"What is the train-test split used for?","options":["Cleaning data","Evaluating model performance on unseen data fairly","Visualizing data","Feature engineering"],"answer":"Evaluating model performance on unseen data fairly"},
{"id":"q5","question":"Which scikit-learn class is used for K-Means clustering?","options":["KNeighborsClassifier","KMeans","LinearRegression","DecisionTreeClassifier"],"answer":"KMeans"}
]',3),

-- ds-3: Power BI
('asgn-ds-3','ds-3','[
{"id":"q1","question":"What is Power Query used for in Power BI?","options":["Creating visuals","Importing, transforming, and shaping data","Writing DAX formulas","Publishing reports"],"answer":"Importing, transforming, and shaping data"},
{"id":"q2","question":"What does DAX stand for?","options":["Data Analysis Expressions","Dynamic Aggregation XML","Database Access Extensions","Data Automation Exchange"],"answer":"Data Analysis Expressions"},
{"id":"q3","question":"Which Power BI feature allows users to ask questions in natural language?","options":["Power Query","Q&A visual","Bookmarks","Drill-through"],"answer":"Q&A visual"},
{"id":"q4","question":"What is a measure in Power BI?","options":["A table column","A calculated value computed at query time using DAX","A data source connection","A report page"],"answer":"A calculated value computed at query time using DAX"},
{"id":"q5","question":"What is Row-Level Security (RLS) used for?","options":["Formatting rows in a table","Restricting data access to specific users based on filters","Sorting table rows","Merging datasets"],"answer":"Restricting data access to specific users based on filters"}
]',3),

-- ds-4: Johns Hopkins Data Science
('asgn-ds-4','ds-4','[
{"id":"q1","question":"In hypothesis testing, what does a p-value less than 0.05 indicate?","options":["Accept the null hypothesis","Strong evidence to reject the null hypothesis","The test was inconclusive","Sample size is too small"],"answer":"Strong evidence to reject the null hypothesis"},
{"id":"q2","question":"Which R package is part of the tidyverse for data manipulation?","options":["ggplot2","dplyr","caret","shiny"],"answer":"dplyr"},
{"id":"q3","question":"What is a random forest?","options":["A single decision tree","An ensemble of decision trees using bagging","A neural network","A clustering algorithm"],"answer":"An ensemble of decision trees using bagging"},
{"id":"q4","question":"What is R Markdown used for?","options":["Creating databases","Producing reproducible documents combining code, output, and text","Building web apps","Training machine learning models"],"answer":"Producing reproducible documents combining code, output, and text"},
{"id":"q5","question":"What does cross-validation help evaluate?","options":["Data quality","How well a model generalises to independent datasets","Database performance","Code efficiency"],"answer":"How well a model generalises to independent datasets"}
]',3),

-- ds-5: Tableau
('asgn-ds-5','ds-5','[
{"id":"q1","question":"What is a Tableau dimension?","options":["A numerical measure","A categorical field used to segment data","A calculated field","A dashboard filter"],"answer":"A categorical field used to segment data"},
{"id":"q2","question":"What does LOD (Level of Detail) expression control?","options":["Chart colours","The granularity at which calculations are performed","Dashboard layout","Data source connection"],"answer":"The granularity at which calculations are performed"},
{"id":"q3","question":"Which Tableau feature allows charts to filter other charts?","options":["Calculated fields","Parameters","Actions (Filter Actions)","LOD expressions"],"answer":"Actions (Filter Actions)"},
{"id":"q4","question":"What is a Tableau extract?","options":["A live database connection","A snapshot of data saved locally for performance","A dashboard sharing link","A SQL query"],"answer":"A snapshot of data saved locally for performance"},
{"id":"q5","question":"What is the purpose of a Tableau story?","options":["Storing raw data","Presenting a sequence of visualisations to convey a narrative","Connecting to databases","Creating calculated fields"],"answer":"Presenting a sequence of visualisations to convey a narrative"}
]',3),

-- cc-1: AWS Solutions Architect
('asgn-cc-1','cc-1','[
{"id":"q1","question":"What does Amazon S3 primarily store?","options":["Virtual machines","Object/file storage (any file type)","Relational databases","DNS records"],"answer":"Object/file storage (any file type)"},
{"id":"q2","question":"Which AWS service provides scalable virtual servers?","options":["RDS","S3","EC2","Lambda"],"answer":"EC2"},
{"id":"q3","question":"What is auto-scaling in AWS?","options":["Manual server resizing","Automatically adding or removing instances based on demand","Fixed server allocation","Database replication"],"answer":"Automatically adding or removing instances based on demand"},
{"id":"q4","question":"What does IAM stand for?","options":["Internet Access Manager","Identity and Access Management","Instance Auto Manager","Internal Application Monitor"],"answer":"Identity and Access Management"},
{"id":"q5","question":"Which AWS service is a managed relational database?","options":["DynamoDB","S3","CloudFront","RDS"],"answer":"RDS"}
]',3),

-- cc-2: Azure Solutions Architect
('asgn-cc-2','cc-2','[
{"id":"q1","question":"What is Azure Active Directory (Azure AD) used for?","options":["Hosting virtual machines","Identity and access management in Azure","Data storage","Network monitoring"],"answer":"Identity and access management in Azure"},
{"id":"q2","question":"Which Azure service hosts containerised applications?","options":["Azure Blob Storage","Azure Kubernetes Service (AKS)","Azure SQL","Azure DevOps"],"answer":"Azure Kubernetes Service (AKS)"},
{"id":"q3","question":"What is Azure Policy used for?","options":["Writing code","Enforcing organisational compliance rules on resources","Monitoring costs","Deploying virtual machines"],"answer":"Enforcing organisational compliance rules on resources"},
{"id":"q4","question":"What does Azure Resource Manager (ARM) provide?","options":["A coding IDE","A management layer for deploying and organising Azure resources","A database engine","A content delivery network"],"answer":"A management layer for deploying and organising Azure resources"},
{"id":"q5","question":"Which Azure service provides serverless computing?","options":["Azure VM","Azure Functions","Azure SQL","Azure Blob Storage"],"answer":"Azure Functions"}
]',3),

-- cc-3: CKA Kubernetes
('asgn-cc-3','cc-3','[
{"id":"q1","question":"What is a Kubernetes Pod?","options":["A physical server","The smallest deployable unit that can contain one or more containers","A storage volume","A network namespace"],"answer":"The smallest deployable unit that can contain one or more containers"},
{"id":"q2","question":"Which Kubernetes object ensures a set number of Pod replicas is always running?","options":["Service","Ingress","ReplicaSet / Deployment","ConfigMap"],"answer":"ReplicaSet / Deployment"},
{"id":"q3","question":"What does kubectl apply -f do?","options":["Deletes a resource","Creates or updates resources from a YAML/JSON file","Lists all pods","Logs into a container"],"answer":"Creates or updates resources from a YAML/JSON file"},
{"id":"q4","question":"What is a Kubernetes Service used for?","options":["Storing secrets","Providing stable network access to a set of Pods","Managing storage","Running scheduled jobs"],"answer":"Providing stable network access to a set of Pods"},
{"id":"q5","question":"What is a PersistentVolume (PV) in Kubernetes?","options":["A temporary container storage","A cluster-wide storage resource provisioned by an admin","A network policy","A pod configuration"],"answer":"A cluster-wide storage resource provisioned by an admin"}
]',3),

-- cc-4: Google Cloud Architect
('asgn-cc-4','cc-4','[
{"id":"q1","question":"Which GCP service is equivalent to AWS EC2?","options":["Cloud Storage","BigQuery","Compute Engine","Cloud Functions"],"answer":"Compute Engine"},
{"id":"q2","question":"What is BigQuery used for?","options":["Hosting web applications","Serverless data warehouse for large-scale analytics","Container orchestration","DNS management"],"answer":"Serverless data warehouse for large-scale analytics"},
{"id":"q3","question":"What does GKE stand for?","options":["Google Kubernetes Engine","Google Key Exchange","Global Kernel Extension","Google Knowledge Engine"],"answer":"Google Kubernetes Engine"},
{"id":"q4","question":"Which GCP product provides a managed message queue?","options":["Cloud SQL","Cloud Armor","Pub/Sub","Dataflow"],"answer":"Pub/Sub"},
{"id":"q5","question":"What is Cloud Armor used for?","options":["Storing data","DDoS protection and web application firewall (WAF)","Container management","Data analytics"],"answer":"DDoS protection and web application firewall (WAF)"}
]',3),

-- cc-5: Terraform
('asgn-cc-5','cc-5','[
{"id":"q1","question":"What language does Terraform use to define infrastructure?","options":["YAML","JSON","HCL (HashiCorp Configuration Language)","XML"],"answer":"HCL (HashiCorp Configuration Language)"},
{"id":"q2","question":"What does terraform plan do?","options":["Applies changes immediately","Shows a preview of changes without applying them","Destroys resources","Initializes a working directory"],"answer":"Shows a preview of changes without applying them"},
{"id":"q3","question":"What is a Terraform module?","options":["A cloud provider","A reusable, shareable collection of Terraform configurations","A state file","An output variable"],"answer":"A reusable, shareable collection of Terraform configurations"},
{"id":"q4","question":"What does the Terraform state file track?","options":["CI/CD pipelines","The current state of managed infrastructure","SSH keys","DNS records"],"answer":"The current state of managed infrastructure"},
{"id":"q5","question":"Which command applies Terraform changes to real infrastructure?","options":["terraform init","terraform plan","terraform apply","terraform validate"],"answer":"terraform apply"}
]',3),

-- re-1: Renewable Energy Specialization
('asgn-re-1','re-1','[
{"id":"q1","question":"What does a photovoltaic (PV) cell convert?","options":["Wind to electricity","Sunlight directly into electricity","Heat to electricity","Water to electricity"],"answer":"Sunlight directly into electricity"},
{"id":"q2","question":"What is the capacity factor of a power plant?","options":["Maximum possible output","Ratio of actual output to maximum possible output over time","Installation cost per watt","Number of panels installed"],"answer":"Ratio of actual output to maximum possible output over time"},
{"id":"q3","question":"Which renewable source generates power from water flow?","options":["Solar","Wind","Hydropower","Geothermal"],"answer":"Hydropower"},
{"id":"q4","question":"What is net metering?","options":["Measuring panel temperature","A billing mechanism allowing solar owners to sell excess power back to the grid","A type of wind turbine","A battery storage system"],"answer":"A billing mechanism allowing solar owners to sell excess power back to the grid"},
{"id":"q5","question":"What does a smart grid enable?","options":["Only one-way power flow","Two-way communication between utilities and consumers for better energy management","Fossil fuel storage","Manual meter reading"],"answer":"Two-way communication between utilities and consumers for better energy management"}
]',3),

-- re-2: LEED Green Associate
('asgn-re-2','re-2','[
{"id":"q1","question":"What does LEED stand for?","options":["Leadership in Energy and Environmental Design","Low Energy Efficiency Development","Licensed Environmental Engineering Department","Land and Energy Efficiency Directive"],"answer":"Leadership in Energy and Environmental Design"},
{"id":"q2","question":"Which organization administers the LEED certification?","options":["ISO","USGBC (U.S. Green Building Council)","NABCEP","IEEE"],"answer":"USGBC (U.S. Green Building Council)"},
{"id":"q3","question":"What is the highest level of LEED certification?","options":["LEED Certified","LEED Silver","LEED Gold","LEED Platinum"],"answer":"LEED Platinum"},
{"id":"q4","question":"Which LEED credit category focuses on reducing potable water use?","options":["Sustainable Sites","Materials and Resources","Water Efficiency","Indoor Environmental Quality"],"answer":"Water Efficiency"},
{"id":"q5","question":"What is a key strategy for earning LEED Energy & Atmosphere credits?","options":["Using more concrete","Installing energy-efficient HVAC systems and renewable energy","Increasing building size","Using single-pane windows"],"answer":"Installing energy-efficient HVAC systems and renewable energy"}
]',3),

-- re-3: SEA Sustainability
('asgn-re-3','re-3','[
{"id":"q1","question":"What does ESG stand for?","options":["Energy, Safety, Governance","Environmental, Social, and Governance","Engineering Standards Group","Economic Sustainability Guide"],"answer":"Environmental, Social, and Governance"},
{"id":"q2","question":"What are Scope 1 emissions?","options":["Indirect emissions from purchased electricity","Direct emissions from owned or controlled sources","Emissions from the supply chain","Emissions from product use"],"answer":"Direct emissions from owned or controlled sources"},
{"id":"q3","question":"What are the UN Sustainable Development Goals (SDGs)?","options":["UN trade agreements","17 global goals to achieve a better world by 2030","National environmental regulations","Corporate sustainability targets"],"answer":"17 global goals to achieve a better world by 2030"},
{"id":"q4","question":"What is a Life Cycle Assessment (LCA)?","options":["A financial audit","An analysis of environmental impacts throughout a product or service life","A carbon offset program","A HR performance review"],"answer":"An analysis of environmental impacts throughout a product or service life"},
{"id":"q5","question":"What does carbon neutrality mean?","options":["Using only renewable energy","Balancing carbon emissions with equivalent carbon removal or offsets","Producing zero waste","Eliminating all fossil fuel use"],"answer":"Balancing carbon emissions with equivalent carbon removal or offsets"}
]',3),

-- re-4: GRI Professional
('asgn-re-4','re-4','[
{"id":"q1","question":"What does GRI stand for?","options":["Green Reporting Initiative","Global Reporting Initiative","General Resource Index","Governance and Risk Indicators"],"answer":"Global Reporting Initiative"},
{"id":"q2","question":"What is double materiality in GRI reporting?","options":["Reporting financial data twice","Considering both impact on people/environment AND financial effects on the organisation","Auditing the report twice","Translating the report into two languages"],"answer":"Considering both impact on people/environment AND financial effects on the organisation"},
{"id":"q3","question":"What are GRI Universal Standards?","options":["Standards only for large companies","Foundational reporting requirements applicable to all organisations","Standards for the energy sector only","Optional guidelines for SMEs"],"answer":"Foundational reporting requirements applicable to all organisations"},
{"id":"q4","question":"What is a materiality assessment?","options":["Measuring building materials","A process to identify sustainability topics most significant to the organisation and stakeholders","A financial audit","A legal compliance check"],"answer":"A process to identify sustainability topics most significant to the organisation and stakeholders"},
{"id":"q5","question":"What is assurance in sustainability reporting?","options":["Insurance for the company","Independent third-party verification that the report is accurate and reliable","Internal review by staff","A government certification"],"answer":"Independent third-party verification that the report is accurate and reliable"}
]',3),

-- re-5: NABCEP Solar PV
('asgn-re-5','re-5','[
{"id":"q1","question":"What does NABCEP stand for?","options":["National Association of Board-Certified Energy Professionals","North American Board of Certified Energy Practitioners","National Agency for Building Clean Energy Programs","North American Bureau of Climate and Energy Policy"],"answer":"North American Board of Certified Energy Practitioners"},
{"id":"q2","question":"What is the purpose of a solar charge controller?","options":["Convert DC to AC power","Regulate voltage and current from solar panels to protect batteries","Measure solar irradiance","Connect panels in series"],"answer":"Regulate voltage and current from solar panels to protect batteries"},
{"id":"q3","question":"What does NEC Article 690 cover?","options":["Electrical wiring for homes","Safety requirements specifically for solar photovoltaic systems","Grid interconnection","Battery storage regulations"],"answer":"Safety requirements specifically for solar photovoltaic systems"},
{"id":"q4","question":"What is shading analysis used for in solar design?","options":["Choosing panel colour","Determining how shadows affect system output throughout the year","Calculating roof load","Measuring wind speed"],"answer":"Determining how shadows affect system output throughout the year"},
{"id":"q5","question":"What is the function of a solar inverter?","options":["Store energy for night use","Convert DC electricity from panels into AC electricity for use in buildings","Measure panel temperature","Connect to the internet"],"answer":"Convert DC electricity from panels into AC electricity for use in buildings"}
]',3);

-- ── VERIFY ─────────────────────────────────────────────────

SELECT 'users'       AS tbl, COUNT(*) AS cnt FROM users
UNION ALL
SELECT 'courses',      COUNT(*) FROM courses
UNION ALL
SELECT 'modules',      COUNT(*) FROM modules
UNION ALL
SELECT 'assignments',  COUNT(*) FROM assignments
UNION ALL
SELECT 'enrollments',  COUNT(*) FROM enrollments;

-- Expected:
-- users       | 10
-- courses     | 30
-- modules     | 90
-- assignments | 30
-- enrollments |  6
