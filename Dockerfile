# Overridable so CI can pull the base image through the GitLab Dependency
# Proxy. The default keeps plain `docker build .` working unchanged.
# Slim, not the full python image: the full one is a build image (gcc, -dev
# packages, kernel headers, ImageMagick, MariaDB/PostgreSQL client libraries)
# that Dashy never uses at runtime, and it carried most of the image's CVEs.
# Every Python dependency is pure Python, so nothing needs compiling.
ARG BASE_IMAGE=python:3.12-slim-trixie
FROM ${BASE_IMAGE}

SHELL ["/bin/bash", "-c"]

# Install Nginx, create dashy dir, create dashy user with a home folder of /dashy and set the default shell to bash.
# apt upgrade first: the python base image can lag behind Debian security fixes
# (e.g. libbrotli1 for CVE-2026-111497), and a rebuild alone doesn't pick them up.
# ffmpeg is needed for the live view and thumbnails. No python3-venv: the
# image's own Python has venv built in, and Debian's package would only pull
# in a second Python.
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends nginx ffmpeg && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir /dashy && useradd dashy -d /dashy -s /bin/bash

WORKDIR /dashy

COPY . .

RUN chown -R dashy:dashy /dashy && chmod 755 /dashy && \
    su dashy -c "python -m venv .venv && source .venv/bin/activate && pip install --no-cache-dir -r requirements.txt"

CMD ["bash", "docker-start.sh"]
