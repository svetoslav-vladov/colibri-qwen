# colibri-qwen

A Docker setup that runs **Qwen3.6-35B-A3B** (colibri i4 quant, gs64) on the [colibri](https://github.com/JustVugg/colibri) CPU inference engine. `coli web` serves a web dashboard plus an OpenAI- and Anthropic-compatible API.

The build is self-contained: the Dockerfile clones colibri at `COLIBRI_REF`, builds the web dashboard and the engines in `ENGINES` (`ARCH=native`), and ships a slim runtime that runs as uid 1000. No colibri source lives on the host.

## Requirements

- Linux host with Docker and Compose (`docker compose` or `docker-compose`).
- About 40 GB of free RAM for the container (`MEM_LIMIT`, no swap).
- The model files, downloaded beforehand (see below).

## Model files

The model stays outside the project and is mounted **read-only**:

```
${MODELS_DIR}/${MODEL}   →   /models/${MODEL_NAME}   (ro)
e.g. /mnt/BigSSD/ai-models/llms/colibri/qwen36-35b
```

Download `Kreuzzelg/qwen36-35b-a3b-colibri-i4-gs64` (~23 GB) into that folder.

## Setup

```sh
cp .env.example .env      # adjust paths and limits
docker compose up -d --build
```

Dashboard and API: `http://localhost:11006` (port from `PORT`).

## Configuration (`.env`)

Every value is required; compose fails if one is missing.

| Key | Default | Meaning |
|---|---|---|
| `COMPOSE_PROJECT_NAME` | `colibri-qwen` | Compose project name |
| `MODELS_DIR` | `/mnt/BigSSD/ai-models/llms` | Root of the host model store |
| `MODEL` | `colibri/qwen36-35b` | Model folder below `MODELS_DIR` |
| `MODEL_NAME` | `qwen36-35b` | Folder name inside the container |
| `DATA_DIR` | `./data` | Reserved; not mounted yet |
| `PORT` | `11006` | Host port for dashboard and API |
| `COLIBRI_REF` | `0a5504a` | colibri git commit to build |
| `ENGINES` | `qwen36` | Engine make targets to build |
| `COLI_RAM` | `32` | RAM budget for colibri (GB, `--ram`) |
| `MEM_LIMIT` | `40g` | Container memory limit (no swap) |
| `CPUS` | `10` | Container CPU limit |
| `COLI_ALLOW_INSECURE_BIND` | `1` | Allows colibri to bind to `0.0.0.0` |

## Test results (km-lx)

Run on 2026-11-22 (v0.1.0), Ryzen 9 3900X, 64 GB DDR4, CPU only:

| | |
|---|---|
| Generation speed | **3.6 tok/s** |
| Time to first token | 7.8 s |
| I/O wait | 0% (all 256 experts per layer cached in RAM) |
| Time split | attention 48%, experts 26%, other 27% |

The model fits in RAM, so speed is bound by CPU and memory, not disk. colibri pays off only for models much larger than RAM. For a model this size, a GPU engine (Strata, llama.cpp) on the RX 6600 is far faster (about 30 tok/s). For comparison, GLM-5.2 on colibri (`poc/colibri-glm5.2`) ran at about 15 s per token with 91% I/O wait.

## Notes

- The API has no authentication. Keep the port on a trusted network.
- Sibling setup: `poc/colibri-glm5.2` (GLM-5.2, port 11005).

See [CHANGELOG.md](CHANGELOG.md) for history.
