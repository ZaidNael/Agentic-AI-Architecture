# Agentic-AI-Architecture
# Agentic-AI-Project# Software Design Document: Agentic-AI-Project

**Version:** 1.0

**Date:** 2025-07-16

## 1. Introduction

### 1.1 Purpose
This document provides a comprehensive design specification for the Agentic-AI-Project. It details the system architecture, individual component design, data schemas, external and internal interfaces, and operational procedures. This document is intended for developers, system administrators, and project stakeholders to understand the system's structure and functionality.



### 1.3 Definitions, Acronyms, and Abbreviations
*   **AI:** Artificial Intelligence
*   **API:** Application Programming Interface
*   **CI/CD:** Continuous Integration/Continuous Deployment
*   **DB:** Database
*   **LLM:** Large Language Model
*   **MVC:** Model-View-Controller
*   **RAG:** Retrieval-Augmented Generation
*   **UI:** User Interface
*   **YAML:** YAML Ain't Markup Language

---

## 2. System Overview

The Agentic-AI-Project is a self-contained platform for deploying and managing AI agents. It leverages a microservices architecture to ensure modularity and scalability. Users interact with the system via a PHP-based web frontend, which communicates with backend AI services. The entire environment is containerized using Docker and orchestrated by Docker Compose, ensuring consistency across development, testing, and production environments.



## 3. System Architecture

The architecture is designed for separation of concerns, with distinct services for frontend, AI logic, data storage, and infrastructure management.

### 3.1 Architectural Diagram

```
+---------------------------------------------------------------------------------+
|                                      User via Browser                           |
+---------------------------------------------------------------------------------+
                                           | (HTTPS)
+---------------------------------------------------------------------------------+
| Nginx (Reverse Proxy & SSL Termination)                                         |
|                                                                                 |
|  - Routes `/` to Web Frontend                                                   |
|  - Routes `/api/chat` to Chat-Bot Service                                       |
|  - Routes `/api/hr` to HR-Agent Service                                         |
+---------------------------------------------------------------------------------+
      |                      |                                  |
      | (HTTP)               | (HTTP)                           | (HTTP)
+-----v----------------+ +---v--------------------------+ +-----v------------------+
| Web (PHP-FPM)        | | AI-Services (Python/FastAPI) | | Ollama Service         |
| - User Interface     | |                              | | - Hosts LLMs           |
| - Account Mgmt       | |  - Chat-Bot Service          | | - Provides AI inference|
+----------------------+ |  - HR-Agent Service          | +------------------------+
      |                  +------------------------------+
      | (SQL)                          | (SQL)      | (Vector)
+-----v----------------+ +-------------v------------+ +v-------------------------+
| PostgreSQL Databases | | PostgreSQL Databases     | | ChromaDB                 |
| - dashboard-db       | | - chat-bot-db            | | - Vector Embeddings      |
|                      | | - hr-agent-db            | | for RAG                  |
+----------------------+ +--------------------------+ +--------------------------+

```

### 3.2 Component Breakdown

*   **Reverse Proxy (`nginx/`)**: The single entry point for all traffic. It handles SSL and routes requests to the appropriate backend service.
*   **Web Frontend (`web/`)**: A PHP application responsible for rendering the UI and handling user interactions.
*   **AI Services (`ai-services/`)**: The core logic of the platform, containing two distinct Python microservices.
*   **LLM Hosting (`ollama/`)**: A dedicated service to run and serve Large Language Models locally.
*   **Databases (`database/`)**: Contains three PostgreSQL instances and one ChromaDB instance for data persistence.
*   **Monitoring (`monitoring/`)**: Prometheus and Grafana provide a complete monitoring and visualization solution.
*   **CI/CD (`.github/workflows/`)**: GitHub Actions workflows automate the build, test, and deployment processes.

---

## 4. Component Design

### 4.1 Nginx
*   **`nginx.conf`**: Main configuration file.
*   **`default.conf`**: Defines server blocks for routing traffic to different services based on the request path.
*   **Responsibilities**: Load balancing, SSL termination, and request routing.





## 5. Data Design

### 5.1 PostgreSQL Schemas
*   **`dashboard-db`**:
    *   `users`: (user_id, username, password_hash, email, created_at)
    *   `sessions`: (session_id, user_id, token, expires_at)
*   **`chat-bot-db`**:
    *   `documents`: (doc_id, filename, status, uploaded_at)
    *   `chat_history`: (chat_id, user_id, message, response, timestamp)
*   **`hr-agent-db`**:
    *   `jobs`: (job_id, title, description_text)
    *   `candidates`: (candidate_id, name, email, resume_text)
    *   `scores`: (score_id, job_id, candidate_id, score, breakdown)

### 5.2 ChromaDB Schema
*   **Collections**: A collection is created for each user or context to store document chunks.
*   **Schema (`models/chroma_schema.py`)**:
    *   **Embedding**: The vector representation of the text chunk.
    *   **Metadata**: `{ "doc_id": ..., "chunk_id": ..., "source_file": ... }`

---

## 6. CI/CD and DevOps

### 6.1 GitHub Actions (`.github/workflows/`)
*   **`code-quality.yml`**: Runs linters and static analysis on every push.
*   **`testing.yml`**: Executes unit and integration tests.
*   **`dev-workflow.yml`**: Deploys successful builds from the `develop` branch to a staging environment.
*   **`releases.yml`**: Creates a new release and deploys to production when a tag is pushed.

### 6.2 Docker Compose (`docker-compose.yml`)
*   Defines all services, their build contexts, dependencies, networks, and volumes.
*   Provides a single command (`docker-compose up`) to launch the entire platform.

### 6.3 Monitoring (`monitoring/`)
*   **Prometheus (`prometheus.yml`)**: Configured to scrape metrics from all services (e.g., API latency, error rates, resource usage).
*   **Grafana (`provisioning/`)**: Pre-configured with a dashboard to visualize the metrics collected by Prometheus.
*   **Alertmanager (`config.yml`)**: Defines rules for sending alerts when critical thresholds are breached.

---

## 7. Security

*   **Authentication**: User authentication is handled by the PHP frontend, with password hashing.
*   **Authorization**: API routes are protected and will require authentication tokens.
*   **Network**: Services communicate over a private Docker network. Only Nginx is exposed to the public internet.
*   **SSL/TLS**: Nginx and Certbot are configured to enforce HTTPS on all external traffic.