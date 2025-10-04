# 🧩 AI Demo Hub - Infrastructure

This repository contains the **Docker-based infrastructure** for the AI Demo Hub project, including backend, frontend, database, n8n automation, and monitoring services.

---

## 🚀 Structure

```
ai-demo-hub-infra/
│
├── backend/         # Spring Boot backend (API)
│   ├── config/
│   ├── logs/
│   ├── data/
│   └── Dockerfile
│
├── frontend/        # React + Vite + Tailwind frontend
│   ├── config/
│   ├── dist/
│   └── Dockerfile
│
├── database/        # PostgreSQL / MySQL setup
│   ├── init/
│   ├── data/
│   ├── backups/
│   └── Dockerfile
│
├── n8n/             # n8n automation workflows
│   ├── config/
│   ├── data/
│   └── Dockerfile
│
├── monitoring/      # Grafana / Prometheus
│   ├── grafana/
│   ├── logs/
│   └── prometheus.yml
│
├── docker-compose.yml
└── .gitignore
```

---

## 🧱 Services

| Service     | Description                              | Tech Stack            |
|--------------|-------------------------------------------|------------------------|
| **Backend**  | REST API and AI logic                    | Spring Boot, Java 21   |
| **Frontend** | Web interface                            | React, Vite, Tailwind  |
| **Database** | Data persistence                         | PostgreSQL/MySQL       |
| **n8n**      | Automation and AI pipeline orchestration  | n8n, Docker            |
| **Monitoring** | Logs and metrics visualization           | Grafana, Prometheus    |

---

## ⚙️ How to Run

1. Create your `.env` file in the root directory.
2. Build and start containers:
   ```bash
   docker compose up -d
   ```
3. Access the services:
   - Frontend: `http://localhost:5173`
   - Backend: `http://localhost:8080`
   - n8n: `http://localhost:5678`
   - Grafana: `http://localhost:3000`

---

## 🔒 Notes
- Sensitive credentials are excluded via `.env` and `.gitignore`.
- Logs and data directories are mounted as volumes for persistence.
- Designed for local development and demo environments.

---

## 🧠 Author
**Miguel Díaz**  
AI Engineer / Fullstack Developer  
[GitHub Profile](https://github.com/MikeDiaz-Pro)
