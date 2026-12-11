# nanobot publishes no official image yet, see: https://github.com/HKUDS/nanobot/blob/v0.5.0/Dockerfile
# this installs the released package from PyPI on the same base, and uses the upstream entrypoint of the same version
FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl git bubblewrap openssh-client libmagic1 && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV VIRTUAL_ENV=/app/.venv
ENV PATH="/app/.venv/bin:$PATH"
RUN uv venv --seed "$VIRTUAL_ENV" && \
    uv pip install --python "$VIRTUAL_ENV/bin/python" --no-cache nanobot-ai==0.5.0

ENV TIKTOKEN_CACHE_DIR=/usr/local/share/tiktoken
RUN python -c "import tiktoken; tiktoken.get_encoding('cl100k_base')"

RUN useradd -m -u 1000 -s /bin/bash nanobot && \
    mkdir -p /home/nanobot/.nanobot && \
    chown -R nanobot:nanobot /home/nanobot /app/.venv

ADD https://raw.githubusercontent.com/HKUDS/nanobot/v0.5.0/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 755 /usr/local/bin/entrypoint.sh

ENV HOME=/home/nanobot
ENV PYTHONUNBUFFERED=1 PYTHONFAULTHANDLER=1

EXPOSE 8765

ENTRYPOINT ["entrypoint.sh"]
CMD ["gateway"]
