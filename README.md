# 🏫 Project C.A.C.C.A.
**C**lassroom **A**ttendance **C**ounter **C**omponent **A**pplication

![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-005571?style=for-the-badge&logo=fastapi)
![Redis](https://img.shields.io/badge/redis-%23DD0031.svg?style=for-the-badge&logo=redis&logoColor=white)
![React](https://img.shields.io/badge/react-%2320232a.svg?style=for-the-badge&logo=react&logoColor=%2361DAFB)
![NodeJS](https://img.shields.io/badge/node.js-6DA55F?style=for-the-badge&logo=node.js&logoColor=white)

Welcome to **Project C.A.C.C.A.**!
This repository is a hands-on exercise designed to demonstrate the concepts of **Composable Architecture**, the **MACH Framework**, and the creation of a **PBC (Packaged Business Capability)** according to Gartner's definitions.

## 🎯 Project Objective
The business case is simple: track the number of people currently inside university classrooms in real-time using (simulated) optical sensors — across **multiple rooms simultaneously**.

Instead of building a traditional monolithic application, we have engineered the solution as a single, isolated, and resilient "building block" (PBC) that is ready to be seamlessly integrated into larger ecosystems.

## 🧱 Composable Architecture

This project consists of four fundamental blocks, executed and orchestrated via **Docker Compose**:

1. **The Brain (Business Logic / API):** A lightweight Python application (**FastAPI**) that receives signals from the sensors, performs the calculation, and returns the data. It satisfies the "API-first" principle of the MACH paradigm and supports **multiple rooms** via a `?room=` query parameter.
2. **The Memory (Private Database):** An in-memory database (**Redis**) to keep track of all room counters. Completely invisible from the outside and isolated within the Docker network.
3. **The Face (Microfrontend):** A **React** single-page application built with **Vite** and served at runtime by an **Express** (Node.js) server. A single Docker image supports two display modes, configured via environment variables:
   - `MODE=room` — live big-number counter for a single room.
   - `MODE=building` — auto-refreshing card grid showing all monitored rooms.

---

## 📁 Project Structure

```
.
├── api/                           # FastAPI backend
│   ├── server.py
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/                      # React + Express frontend
│   ├── src/
│   │   ├── App.jsx                # fetches /config, routes to correct view
│   │   ├── index.css
│   │   └── components/
│   │       ├── RoomMonitor.jsx    # single-room live counter
│   │       └── BuildingList.jsx   # all-rooms overview grid
│   ├── server.js                  # Express: serves /config + built React app
│   ├── package.json
│   ├── vite.config.js
│   └── Dockerfile                 # multi-stage: Vite build → Node runtime
├── nginx/                         # optional Nginx config (scale-up scenario)
├── terraform/                     # OpenTofu config for Multipass Swarm cluster
│   ├── main.tf                    #   Multipass provider + VM resources
│   ├── variables.tf               #   image, CPUs, RAM, worker count
│   ├── swarm.tf                   #   null_resource provisioners for Swarm init/join
│   ├── outputs.tf                 #   handy commands printed after apply
│   └── cloud-init.yaml            #   installs Docker at first boot
├── docker-compose.yml             # base stack (api + redis)
├── docker-compose.persistent.yml  # base stack with Redis AOF persistence
├── docker-compose.frontend.yml    # full stack (api + redis + both frontends)
├── test.sh                        # curl-based integration tests (two rooms)
└── flush_redis.sh                 # resets all room counters
```

---

## 🚀 How to run

### Prerequisites
* [Docker](https://docs.docker.com/get-docker/) installed on your machine.
* [Docker Compose](https://docs.docker.com/compose/install/) (included in recent versions of Docker Desktop).

### API only

```bash
docker compose up -d --build
```

### Full stack with frontends

```bash
docker compose -f docker-compose.frontend.yml up -d --build
```

| Service | URL | Description |
|---|---|---|
| API | http://localhost:8000 | FastAPI + Swagger docs at `/docs` |
| Room Monitor | http://localhost:3000 | Live counter for a single room |
| Building Overview | http://localhost:3001 | All-rooms card grid |

### With Redis persistence (AOF)

```bash
docker compose -f docker-compose.persistent.yml up -d --build
```

---

## 🌐 API Reference

| Method | Endpoint | Params | Description |
|---|---|---|---|
| `GET` | `/` | `?room=<name>` | Current count for a room |
| `GET` | `/rooms` | — | All rooms and their counts |
| `POST` | `/entry` | `?room=<name>` | Increment count (+1) |
| `POST` | `/exit` | `?room=<name>` | Decrement count (−1, min 0) |

The `room` parameter defaults to `default` if omitted.

### Quick examples

```bash
# someone enters aula1
curl -X POST "http://localhost:8000/entry?room=aula1"

# someone leaves aula1
curl -X POST "http://localhost:8000/exit?room=aula1"

# check aula1
curl "http://localhost:8000/?room=aula1"

# list all rooms
curl "http://localhost:8000/rooms"
```

---

## 🧪 Testing

Run the integration test suite (requires a running stack):

```bash
bash test.sh
```

Reset all counters before a clean test run:

```bash
./flush_redis.sh
```

---

## ⚙️ Frontend environment variables

| Variable | Default | Description |
|---|---|---|
| `MODE` | `room` | `room` for single-room view, `building` for all-rooms overview |
| `ROOM` | `default` | Room name to monitor (only used when `MODE=room`) |
| `API_URL` | `http://localhost:8000` | Base URL of the API as seen from the **browser** |
| `PORT` | `3000` | Port the Express server listens on |

---

## 🏗️ Deploy on a Docker Swarm with Terraform

The `terraform/` directory contains a fully automated OpenTofu configuration that:

1. Provisions a **manager** VM and N **worker** VMs via Multipass
2. Installs Docker on each (via `cloud-init.yaml`)
3. Bootstraps a Docker Swarm (init on manager, join on workers)

### Prerequisites

- [OpenTofu](https://opentofu.org/docs/intro/install/) (`tofu`) or Terraform
- [Multipass](https://multipass.run/) installed and running

### Deploy the cluster

```bash
cd cacca/terraform

# Download the Multipass provider plugin
tofu init

# Preview what will be created
tofu plan

# Create VMs + bootstrap Swarm (takes ~3–5 min)
tofu apply -auto-approve

# Verify
multipass list
multipass exec manager -- docker node ls
```

### Deploy the CACCA stack

```bash
# Get the manager's IP
MANAGER_IP=$(multipass info manager | grep IPv4 | awk '{print $2}')

# Transfer the compose file
multipass transfer docker-compose.frontend.yml manager:docker-compose.frontend.yml

# Deploy
multipass exec manager -- \
  sh -c "MANAGER_IP=$MANAGER_IP docker stack deploy --detach -c docker-compose.frontend.yml cacca"

# Check services
multipass exec manager -- docker stack services cacca
```

| Service | URL | Description |
|---|---|---|
| API | `http://<MANAGER_IP>:8000` | FastAPI backend |
| Room Monitor | `http://<MANAGER_IP>:3000` | Single-room live counter |
| Building Overview | `http://<MANAGER_IP>:3001` | All-rooms overview |

### Tear down

```bash
# Remove the stack
multipass exec manager -- docker stack rm cacca

# Destroy all VMs
tofu destroy -auto-approve
```

### Terraform layout

```
terraform/
├── main.tf           ← Multipass provider + VM resources
├── variables.tf      ← image, CPUs, RAM, worker count
├── swarm.tf          ← null_resource provisioners for Swarm init/join
├── outputs.tf        ← handy commands printed after apply
└── cloud-init.yaml   ← installs Docker at first boot
```
