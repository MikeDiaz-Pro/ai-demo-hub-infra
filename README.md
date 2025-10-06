# 🧩 AI Demo Hub - Infrastructure

This repository contains the **Docker-based infrastructure** for the **AI Demo Hub** project — a full-stack AI integration environment combining backend, frontend, databases, automation, and monitoring.

The stack is designed for local and demo environments, providing a clean foundation for AI workflows, LangChain integrations, and low-code orchestration.

---

## 🚀 Project Structure

```
ai-demo-hub-infra/
│
├── backend/          # Spring Boot backend (JAR runtime)
│   ├── config/
│   ├── data/
│   ├── logs/
│   ├── app.jar
│   └── Dockerfile
│
├── database/         # PostgreSQL setup
│   ├── backups/
│   ├── data/
│   └── init/
│       ├── 00-config.sql
│       ├── 10-ai-demo-hub-schema.sql
│       └── 20-preload-catalogs.sql
│
├── mongodb/          # MongoDB configuration and data
│   ├── data/
│   └── init/
│       ├── 00-conf.js
│       └── 10-structure.js
│
├── frontend/         # React + Vite build served via Nginx
│   ├── config/
│   ├── dist/
│   ├── nginx.conf
│   └── Dockerfile
│
├── n8n/              # Automation workflows and low-code orchestration
│   ├── config/
│   ├── data/
│   ├── .env
│   └── Dockerfile
│
├── monitoring/       # Prometheus and Grafana monitoring stack
│   ├── prometheus.yml
│   ├── prometheus/data/
│   ├── grafana/data/
│   └── logs/
│
├── .env.example
├── docker-compose.yml
├── .gitignore
└── README.md
```

---

## 🧱 Services Overview

| Service       | Description                                   | Base Image                 |
|----------------|-----------------------------------------------|-----------------------------|
| **Backend**    | REST API built with Spring Boot (Java 21)     | `eclipse-temurin:21-jre`   |
| **Frontend**   | Web interface served by Nginx                 | `nginx:stable-alpine`      |
| **PostgreSQL** | Relational database for core application data | `postgres:16`              |
| **MongoDB**    | NoSQL database for chat logs / AI contexts    | `mongo:7`                  |
| **n8n**        | Automation and AI workflow orchestration      | `n8nio/n8n:1.74.0`         |
| **Prometheus** | System metrics monitoring                     | `prom/prometheus:latest`   |
| **Grafana**    | Visualization dashboards for monitoring data  | `grafana/grafana:latest`   |

---

## ⚙️ Environment Variables (.env)

The `.env` file defines container names, ports, credentials, and data paths.

Example excerpt:

```
# ---------- NETWORK ----------
COMPOSE_PROJECT_NAME=ai-demo-hub
NETWORK_NAME=ai-demo-network

# ---------- FRONTEND ----------
FRONTEND_CONTAINER_NAME=ai_demo_frontend
FRONTEND_PORT=80
FRONTEND_DIST=./frontend/dist
FRONTEND_CONF=./frontend/nginx.conf

# ---------- API ----------
API_CONTAINER_NAME=ai_demo_api
API_PORT=8080
API_JAR=./backend/app.jar
```

> ⚠️ Ensure placeholder folders exist before running Docker Compose (e.g., `frontend/dist/`, `backend/app.jar`, `database/init/`).

---

## 🚀 How to Run the Stack

### 1️⃣ Prepare Builds Manually

```bash
# Backend build (Spring Boot)
mvn clean package -DskipTests

# Frontend build (React + Vite)
npm run build
```

Copy results into the infra directories:

```bash
cp ../ai-demo-hub-api/target/app.jar backend/app.jar
cp -r ../ai-demo-hub-frontend/dist frontend/dist/
```

---

### 2️⃣ Start the Containers

```bash
docker compose up -d
```

---

### 3️⃣ Access the Services

| Service     | URL |
|--------------|-----|
| **Frontend** | [http://localhost](http://localhost) |
| **Backend (API)** | [http://localhost:8080](http://localhost:8080) |
| **n8n** | [http://localhost:5678](http://localhost:5678) |
| **Prometheus** | [http://localhost:9090](http://localhost:9090) |
| **Grafana** | [http://localhost:3000](http://localhost:3000) |

---

## 🧩 Notes

- Sensitive credentials are excluded using `.env` and `.gitignore`.
- Data and logs are mounted as **persistent volumes** for each service.
- The project supports **PostgreSQL** and **MongoDB** for hybrid persistence.
- Designed for local development, demos, and production-ready extensions.

---

## 🧠 Author

**Miguel Díaz**  
AI Engineer / Fullstack Developer  
[GitHub Profile](https://github.com/MikeDiaz-Pro)
