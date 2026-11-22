# Changelog
All notable changes to this project will be documented in this file.

## [v0.1.0] 22-11-2026
### Added
- Dockerfile: self-contained multi-stage build; clones github.com/JustVugg/colibri at COLIBRI_REF, builds the web dashboard (web/dist) and the engines listed in ENGINES (ARCH=native), slim runtime (python3, libgomp1) running as uid 1000
- docker-compose.yml: colibri-qwen service (image colibri-qwen-local) running `coli web` (dashboard + OpenAI/Anthropic-compatible API) on host port PORT, model from ./models/MODEL, limits CPUS / MEM_LIMIT (no swap) / COLI_RAM, no-new-privileges, COLI_ALLOW_INSECURE_BIND; every value required from .env
- .env.example: COMPOSE_PROJECT_NAME=colibri-qwen, COLIBRI_REF=0a5504a, ENGINES=qwen36, MODEL=qwen36-35b, COLI_RAM=32, MEM_LIMIT=40g, CPUS=10, PORT=11006, COLI_ALLOW_INSECURE_BIND=1
- .gitignore / .dockerignore: models/ and .env stay out of git and the build context
- model downloaded manually into ./models/<MODEL> (Qwen3.6-35B-A3B, Kreuzzelg/qwen36-35b-a3b-colibri-i4-gs64, ~23 GB)
