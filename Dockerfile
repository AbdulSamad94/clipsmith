FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HOME=/home/clipsmith \
    XDG_CACHE_HOME=/home/clipsmith/.cache

RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    fontconfig \
    fonts-liberation \
    fonts-dejavu-core \
    libgomp1 \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/* \
    && fc-cache -f

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY --from=denoland/deno:bin-2.3.5 /deno /usr/local/bin/deno

RUN useradd --create-home --shell /bin/sh clipsmith

COPY app/ app/
COPY static/ static/
COPY fonts/ fonts/

RUN mkdir -p /app/data /home/clipsmith/.cache \
    && chown -R clipsmith:clipsmith /app /home/clipsmith/.cache

USER clipsmith

EXPOSE 8765

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8765"]
