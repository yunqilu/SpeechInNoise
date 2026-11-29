# SpeechInNoise in Docker.
#
#   docker compose up web          -> http://localhost:8000/jnd/index.html
#   docker compose run --rm test   -> full pytest run (incl. Playwright browser tests)
#
# Optional Whisper/torch (for offline_asr.py and the ASR tests, ~1–2 GB more):
#   docker compose build --build-arg WITH_WHISPER=1
#
# Python 3.11 matches .github/workflows/capstone-tests.yml.

# ---------- base: system + Python deps shared by every target ----------
FROM python:3.11-slim AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    MPLBACKEND=Agg

# ffmpeg: audio conversion in offline_asr.py / prepare_audio.py / generate_pitches.py
# git:    hours.py reads the commit log
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg git \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Same package set as CI ("everything except Whisper").
RUN pip install Flask absl-py "numpy<2" pandas scipy matplotlib seaborn jieba tqdm

ARG WITH_WHISPER=0
RUN if [ "$WITH_WHISPER" = "1" ]; then \
      pip install --index-url https://download.pytorch.org/whl/cpu torch \
   && pip install openai-whisper ; \
    fi

# ---------- web: the local test site (capstone/run_local.py) ----------
FROM base AS web
COPY . /app
# Persistent data lives on the /data volume: run_local.py's capstone/local.db
# and the uploads/ recordings are symlinked there, so no Python code changes.
RUN mkdir -p /data/uploads \
 && ln -sfn /data/uploads /app/uploads \
 && ln -sfn /data/local.db /app/capstone/local.db
ENV PORT=8000
EXPOSE 8000
CMD ["python3", "docker/serve.py"]

# ---------- test: adds pytest + Playwright/Chromium ----------
FROM base AS test
RUN pip install pytest playwright \
 && python -m playwright install --with-deps chromium
COPY . /app
CMD ["bash", "docker/test.sh"]
