ARG COLIBRI_REF

FROM debian:stable-slim AS src
ARG COLIBRI_REF
RUN apt-get update && \
    apt-get install -y --no-install-recommends git ca-certificates && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git clone --filter=blob:none --no-checkout https://github.com/JustVugg/colibri.git . && \
    git checkout "${COLIBRI_REF}" && \
    rm -rf .git

FROM node:22-bookworm-slim AS web
WORKDIR /web
COPY --from=src /src/web/ ./
RUN npm ci --no-audit --no-fund && npm run build

FROM debian:stable-slim AS build
ARG ENGINES
ARG ARCH=native
RUN apt-get update && \
    apt-get install -y --no-install-recommends build-essential make && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=src /src/c/ ./c/
RUN make -C c -j"$(nproc)" ${ENGINES} ARCH=${ARCH}

FROM debian:stable-slim
RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 libgomp1 && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -u 1000 colibri
WORKDIR /app
COPY --chown=1000:1000 --from=build /app/c/ ./c/
COPY --chown=1000:1000 --from=web /web/dist ./web/dist
USER colibri
ENV PYTHONUNBUFFERED=1 PATH=/app/c:$PATH
EXPOSE 8000
ENTRYPOINT ["python3", "/app/c/coli"]
CMD ["--help"]
