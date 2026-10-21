FROM python:3.13-slim

ARG UID=1000
ARG GID=1000

ENV PYTHONUNBUFFERED=1
ENV LANG=C.UTF-8

COPY --from=ghcr.io/astral-sh/uv:0.5.31 /uv /uvx /bin/
COPY pyproject.toml ./
COPY uv.lock ./

ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN uv sync --locked --no-install-project

ADD "https://pypi.org/rss/project/c8y-api/releases.xml" /tmp/c8y_api_versions
RUN uv pip install --python /opt/venv/bin/python --upgrade --refresh-package c8y_api --prerelease allow "c8y-api[filters]"

ADD "https://pypi.org/rss/project/pyc8y/releases.xml" /tmp/pyc8y_versions
RUN uv pip install --python /opt/venv/bin/python --upgrade --refresh-package pyc8y --prerelease allow "pyc8y[filters]"

RUN groupadd --gid $GID jupyter \
 && useradd --uid $UID --gid $GID --create-home jupyter \
 && mkdir -p /home/jupyter/work \
 && chown jupyter:jupyter /home/jupyter/work

ENV HOME=/home/jupyter
USER jupyter
WORKDIR /home/jupyter/work

EXPOSE 8888
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--notebook-dir=/home/jupyter/work"]
