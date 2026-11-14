# satnogs-signal live-service image. The container IS the environment — no host virtualenv.
FROM python:slim

COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/uv

# libgomp1: OpenMP runtime used by numpy/torch on slim images.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgomp1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# The editable install follows the source bind mount in docker-compose.yml.
# pyproject.toml directs uv to the CPU index for torch and torchvision.
COPY pyproject.toml ./
COPY satnogs_signal ./satnogs_signal
# scripts too: deployments that build this image straight from git (no bind
# mount) run /app/scripts/run_poller.py — the image must carry its own tools.
COPY scripts ./scripts
RUN uv pip install --system --no-cache -e .

CMD ["python", "-c", "import satnogs_signal; print('satnogs-signal container ready (no venv)')"]
