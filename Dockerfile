FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1
ENV LANG=C.UTF-8

COPY --from=ghcr.io/astral-sh/uv:0.5.31 /uv /uvx /bin/

RUN apt-get update \
    && apt-get -y upgrade \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work

RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install --system --no-cache \
    "packaging>=24.0" \
    "jupyterlab>=4.1,<4.2" \
    "ipywidgets>=8.1,<9.0" \
    "tqdm>=4.66,<5.0" \
    "paho-mqtt>=2.1,<3.0" \
    "scipy>=1.13,<2.0" \
    "openpyxl>=3.1,<4.0" \
    "seaborn>=0.13,<1.0"
# Add latest version of c8y_api, invalidate cache if there is news on this web page
ADD "https://pypi.org/rss/project/c8y-api/releases.xml" c8y_api_versions
RUN --mount=type=cache,target=/root/.cache/uv \
	uv pip install --system --no-cache-dir --pre c8y_api[filters]

# Add latest version of pyc8y, invalidate cache if there is news of its web page
ADD "https://pypi.org/rss/project/pyc8y/releases.xml" pyc8y_versions
RUN --mount=type=cache,target=/root/.cache/uv \
	uv pip install --system --no-cache-dir --pre pyc8y[filters]

EXPOSE 8888
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--notebook-dir=/work"]
