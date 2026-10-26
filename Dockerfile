# Overridable so CI can pull the base image through the GitLab Dependency
# Proxy. The default keeps plain `docker build .` working unchanged.
ARG BASE_IMAGE=python:3.12
FROM ${BASE_IMAGE}

SHELL ["/bin/bash", "-c"]

# Install Nginx, create dashy dir, create dashy user with a home folder of /dashy and set the default shell to bash.
# apt upgrade first: the python base image can lag behind Debian security fixes
# (e.g. libbrotli1 for CVE-2026-111497), and a rebuild alone doesn't pick them up.
RUN apt update && apt upgrade -y && apt install -y --no-install-recommends nginx python3-venv ffmpeg && \
    mkdir /dashy && useradd dashy -d /dashy -s /bin/bash

WORKDIR /dashy

COPY . .

RUN chown -R dashy:dashy /dashy && chmod 755 /dashy && \
    su dashy -c "python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt"

CMD ["bash", "docker-start.sh"]