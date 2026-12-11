# Changelog
All notable changes to this project will be documented in this file.

## [v0.2.2] 11-12-2026
### Added
- README.md: test results from the 2026-11-22 run on km-lx (3.6 tok/s, TTFT 7.8 s, 0% I/O wait) and conclusion

## [v0.2.1] 11-12-2026
### Added
- README.md: what the setup is, requirements, model files, setup, .env keys, notes
- GitLab remote: origin = git@gitlab.svweb.eu:svetoslav-vladov/colibri-qwen.git

## [v0.2.0] 24-11-2026
### Changed
- New host model layout: model files live in /mnt/BigSSD/ai-models/llms/colibri/qwen36-35b (engine-specific dir), mounted read-only as /models/qwen36-35b; the in-container path is unchanged
- docker-compose.yml: mount `${MODELS_DIR}/${MODEL}:/models/${MODEL_NAME}:ro` instead of ./models; `--model /models/${MODEL_NAME}`
- .env / .env.example: standard keys MODELS_DIR=/mnt/BigSSD/ai-models/llms, MODEL=colibri/qwen36-35b, MODEL_NAME=qwen36-35b, DATA_DIR=./data, PORT=11006 (DATA_DIR reserved, no data mount yet); other keys unchanged
- .gitignore: data/ added
- Model must be re-downloaded to the new path: Kreuzzelg/qwen36-35b-a3b-colibri-i4-gs64 (~23 GB) into /mnt/BigSSD/ai-models/llms/colibri/qwen36-35b

### Removed
- empty ./models directory

## [v0.1.0] 22-11-2026
### Added
- Dockerfile: self-contained multi-stage build; clones github.com/JustVugg/colibri at COLIBRI_REF, builds the web dashboard (web/dist) and the engines listed in ENGINES (ARCH=native), slim runtime (python3, libgomp1) running as uid 1000
- docker-compose.yml: colibri-qwen service (image colibri-qwen-local) running `coli web` (dashboard + OpenAI/Anthropic-compatible API) on host port PORT, model from ./models/MODEL, limits CPUS / MEM_LIMIT (no swap) / COLI_RAM, no-new-privileges, COLI_ALLOW_INSECURE_BIND; every value required from .env
- .env.example: COMPOSE_PROJECT_NAME=colibri-qwen, COLIBRI_REF=0a5504a, ENGINES=qwen36, MODEL=qwen36-35b, COLI_RAM=32, MEM_LIMIT=40g, CPUS=10, PORT=11006, COLI_ALLOW_INSECURE_BIND=1
- .gitignore / .dockerignore: models/ and .env stay out of git and the build context
- model downloaded manually into ./models/<MODEL> (Qwen3.6-35B-A3B, Kreuzzelg/qwen36-35b-a3b-colibri-i4-gs64, ~23 GB)
