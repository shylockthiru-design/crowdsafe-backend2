<p align="center">
  <img src="https://img.shields.io/badge/Python-3.10+-blue?logo=python" alt="Python" />
  <img src="https://img.shields.io/badge/Node.js-20+-green?logo=node.js" alt="Node.js" />
  <img src="https://img.shields.io/badge/React-18-61dafb?logo=react" alt="React" />
  <img src="https://img.shields.io/badge/Docker-Ready-2496ed?logo=docker" alt="Docker" />
  <img src="https://img.shields.io/badge/License-MIT-yellow" alt="License" />
</p>

# 🛡️ CrowdSafe AI

**Real-time crowd stress detection system** powered by computer vision, audio analysis, and deep learning. Designed for live event monitoring, stadiums, concerts, and public gatherings.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Quick Start (Local)](#quick-start-local)
- [Docker Deployment](#docker-deployment)
- [Cloud Deployment](#cloud-deployment)
- [Environment Variables](#environment-variables)
- [AI Pipeline](#ai-pipeline)
- [Dataset Instructions](#dataset-instructions)
- [API Reference](#api-reference)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

CrowdSafe AI monitors live crowd behaviour through:

| Module | What it does |
|--------|-------------|
| **Video Analysis** | YOLOv8 person detection, Farneback optical flow, MediaPipe pose estimation |
| **Audio Analysis** | Real-time microphone capture, MFCC/spectral feature extraction, scream detection |
| **Stress Classifier** | CNN+LSTM hybrid + Random Forest ensemble → fused 0–100 stress score |
| **Alert System** | Automatic SMS (Twilio), email (SMTP), WebSocket broadcast when stress > 70 |
| **Dashboard** | React + TailwindCSS glassmorphism UI with live cameras, heatmap, gauge, timeline |

---

## Architecture

```
┌───────────────┐     WebSocket     ┌───────────────────┐
│   React UI    │ ◄───────────────► │  Node.js Backend  │
│  (Vite+TW4)   │                   │ (Express + WS)    │
└───────────────┘                   └─────┬─────────────┘
                                          │
                                    REST API / WS
                                          │
                                   ┌──────▼──────────┐
                                   │  Python AI       │
                                   │  Pipeline        │
                                   │  ────────────    │
                                   │  YOLO + Flow     │
                                   │  MediaPipe Pose  │
                                   │  Audio Features  │
                                   │  CNN+LSTM / RF   │
                                   └─────────────────┘
```

---

## Tech Stack

| Layer | Technologies |
|-------|-------------|
| **Frontend** | React 18, Vite, TailwindCSS v4, Recharts, Three.js |
| **Backend** | Node.js 20, Express, WebSocket (ws), Twilio, Nodemailer |
| **AI Pipeline** | Python 3.10, PyTorch, Ultralytics YOLOv8, MediaPipe, Librosa, scikit-learn, OpenCV |
| **Deployment** | Docker, Docker Compose, Nginx |

---

## Project Structure

```
crowdsafe-ai/
├── ai-model/                    # Python AI pipeline
│   ├── requirements.txt         # Python dependencies
│   ├── video_analysis/          # Frame extraction, YOLO, optical flow
│   ├── pose_detection/          # MediaPipe pose + posture classification
│   ├── crowd_analysis/          # Density estimation + grid analyser
│   ├── audio_analysis/          # Mic capture, feature extraction, scream detection
│   ├── stress_classifier/       # LSTM, Random Forest, fusion model
│   └── train.py                 # Training pipeline
│
├── backend/                     # Node.js server
│   ├── package.json
│   ├── api/routes.js            # REST endpoints
│   ├── websocket-stream/server.js  # WS server + simulation engine
│   └── alert-system/            # Dispatcher + SMS/email senders
│
├── frontend/                    # React dashboard
│   ├── package.json
│   ├── vite.config.js
│   ├── index.html
│   └── src/
│       ├── App.jsx              # App shell + sidebar + WebSocket
│       ├── main.jsx             # Entry point
│       ├── index.css            # Design system (glassmorphism)
│       ├── components/          # CameraGrid, HeatmapView, StressMeter, AlertPanel, RiskTimeline
│       ├── pages/               # Dashboard, Analytics
│       └── utils/               # websocket.js, api.js
│
├── deployment/                  # Docker configs
│   ├── docker-compose.yml
│   ├── Dockerfile.backend
│   ├── Dockerfile.ai
│   ├── Dockerfile.frontend
│   └── nginx.conf
│
├── datasets/                    # Data storage
│   ├── raw/
│   ├── processed/
│   └── annotations/
│
├── notebooks/                   # Jupyter notebooks
│   ├── 01_data_exploration.ipynb
│   ├── 02_model_training.ipynb
│   └── 03_evaluation.ipynb
│
└── README.md
```

---

## Prerequisites

- **Node.js** ≥ 20.x
- **Python** ≥ 3.10
- **npm** ≥ 9.x
- **Docker** + **Docker Compose** (for containerised deployment)
- **NVIDIA GPU** + CUDA 12.1 (optional, for AI inference acceleration)

---

## Quick Start (Local)

### 1. Clone the repository

```bash
git clone https://github.com/your-username/crowdsafe-ai.git
cd crowdsafe-ai
```

### 2. Start the Backend

```bash
cd backend
npm install
npm run dev
```

The backend starts on:
- **Unified API + WS** → `http://localhost:3001` (WebSocket follows the same port)
- **Simulation mode** auto-starts and streams synthetic stress data.

### 3. Start the Frontend

```bash
cd frontend
npm install
npm run dev
```

The dashboard opens at `http://localhost:5173`. It auto-connects to the WebSocket server and displays live simulated data.

### 4. (Optional) Set up the AI Pipeline

```bash
cd ai-model
pip install -r requirements.txt

# Verify imports
python -c "from stress_classifier.fusion_model import FusionModel; print('✅ AI Pipeline ready')"
```

---

## Docker Deployment

### Full-stack with Docker Compose

```bash
cd deployment
docker-compose up --build
```

Services will start:
| Service | Port | URL |
|---------|------|-----|
| Frontend (Nginx) | 80 | `http://localhost` |
| Backend API | 3001 | `http://localhost:3001/api/status` |
| WebSocket | 8080 | `ws://localhost:8080` |

### Stop all services

```bash
docker-compose down
```

---

## Cloud Deployment

### Netlify (Frontend only)

1. Push the `frontend/` directory to your Git repo
2. Connect the repo to Netlify
3. **Build command:** `npm run build`
4. **Publish directory:** `dist`
5. Set environment variable: `VITE_WS_URL=wss://your-backend.com/ws`

### Render / Railway (Backend)

1. Point to the `backend/` directory
2. **Build command:** `npm install`
3. **Start command:** `node websocket-stream/server.js`
4. Set environment variables (see below)

### AWS EC2 (Full Stack)

1. Launch an EC2 instance (Ubuntu 22.04 + GPU for AI)
2. Install Docker + Docker Compose
3. Clone the repo and run:

```bash
cd deployment
docker-compose up -d --build
```

4. Open port 80 in the security group
5. Access the dashboard at `http://<EC2-PUBLIC-IP>`

---

## Environment Variables

Create a `.env` file in the `backend/` directory:

```env
# Server
PORT=3001
WS_PORT=8080
NODE_ENV=production

# Twilio SMS Alerts (optional)
TWILIO_ACCOUNT_SID=your_account_sid
TWILIO_AUTH_TOKEN=your_auth_token
TWILIO_FROM_NUMBER=+1234567890
TWILIO_TO_NUMBER=+0987654321

# SMTP Email Alerts (optional)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your@email.com
SMTP_PASS=your_app_password
ALERT_EMAIL_TO=security-team@company.com
```

> **Note:** The system operates in **demo/simulation mode** without any API keys. SMS and email alerts will log warnings but won't crash.

---

## AI Pipeline

### Models

| Model | Type | Input | Output |
|-------|------|-------|--------|
| **CNN+LSTM** | PyTorch | Spatial features sequence | Temporal stress score |
| **Random Forest** | scikit-learn | Hand-crafted features | Classification score |
| **Fusion** | Ensemble | 60% LSTM + 40% RF | Final 0–100 stress score |

### Training

```bash
cd ai-model
python train.py \
    --data ../datasets/processed/ \
    --epochs 50 \
    --batch_size 32 \
    --lr 0.001 \
    --output ./checkpoints/
```

### Features Used

- **Vision:** Crowd density, average velocity, flow chaos (variance), bounding box count
- **Pose:** Upright/hunched/fallen/arms-raised counts per frame
- **Audio:** RMS energy, 13 MFCCs, spectral centroid, zero-crossing rate, onset strength

---

## Dataset Instructions

Place your data in the `datasets/` directory:

```
datasets/
├── raw/                # Raw video files (.mp4, .avi)
├── processed/          # Pre-processed feature CSVs
└── annotations/        # Ground truth labels (JSON/CSV)
```

### Annotation Format

```json
{
  "frame_id": 1234,
  "timestamp": "2024-01-15T14:30:00Z",
  "stress_label": 72,
  "zone": "Main Stage",
  "persons_count": 145,
  "annotations": {
    "crowd_mood": "agitated",
    "notable_events": ["surge detected", "loud audio spike"]
  }
}
```

---

## API Reference

### REST Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/status` | System health + current stress overview |
| `GET` | `/api/incidents?limit=50` | Recent incident log |
| `POST` | `/api/alerts` | Manually trigger an alert |
| `GET` | `/api/cameras` | List configured cameras |
| `GET` | `/api/zones` | Current zone-level metrics |
| `POST` | `/api/simulation/start` | Start demo simulation |
| `POST` | `/api/simulation/stop` | Stop demo simulation |

### WebSocket Messages

Connect to `ws://localhost:8080` to receive:

```json
{
  "type": "stress_update",
  "data": {
    "score": 45,
    "riskLevel": "warning",
    "totalPersons": 120,
    "zones": [...],
    "audio": { "rms": 0.042, "classification": "loud" },
    "posture": { "fallen": 0, "armsRaised": 2 },
    "lstmScore": 0.312,
    "rfScore": 0.198,
    "trend": "rising"
  }
}
```

```json
{
  "type": "alert",
  "data": {
    "severity": "critical",
    "zone": "Main Stage",
    "score": 82,
    "message": "CRITICAL — Stress score 82 in Main Stage"
  }
}
```

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

<p align="center">
  Built with ❤️ by the CrowdSafe AI Team
</p>
