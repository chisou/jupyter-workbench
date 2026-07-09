FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1
ENV LANG=C.UTF-8

COPY --from=ghcr.io/astral-sh/uv:0.5.31 /uv /uvx /bin/

WORKDIR /work

RUN uv pip install --system \
    "jupyterlab>=4.1,<5.0" \
    "jupyterlab-lsp[all]" \
    "ipywidgets>=8.1,<9.0" \
    "jupyterlab_execute_time" \
    "tqdm>=4.66,<5.0" \
    "scipy>=1.13,<2.0" \
    "openpyxl>=3.1,<4.0" \
    "seaborn" \
    "plotly" \
    "paho-mqtt>=2.1,<3.0" \
    "duckdb" \
    "ipython-sql" \
    "sqlalchemy" \
    "pyarrow" \
    "polars" \
    "rise" \
    "rich" \
    "loguru" \
    "icecream"

# Install c8y_api — cache-bust on new release
ADD "https://pypi.org/rss/project/c8y-api/releases.xml" /tmp/c8y_api_versions
RUN uv pip install --system --resolution=highest --pre "c8y_api[filters]"

# Install pyc8y — cache-bust on new release
ADD "https://pypi.org/rss/project/pyc8y/releases.xml" /tmp/pyc8y_versions
RUN uv pip install --system --resolution=highest --pre "pyc8y[filters]"

# Force packaging>=23.2 LAST — overrides any downgrade from above installs
RUN uv pip install --system "packaging>=24.0"

EXPOSE 8888
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--notebook-dir=/work"]
