# Clean-environment run of the penguins demo: quality checks, the three experiments
# against a throwaway MLflow store, then every plot and table written to /out.
#   docker build -t ds-penguins ds/
#   docker run --rm --network none -v "$PWD/ds/gallery/penguins:/out" ds-penguins
FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim

# git: skore is installed from a pinned commit. graphviz: skrub draws the pipeline graph.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git graphviz \
    && rm -rf /var/lib/apt/lists/*

ENV UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_FROZEN=1 \
    MPLBACKEND=Agg \
    MLFLOW_DISABLE_TELEMETRY=true \
    DO_NOT_TRACK=true \
    MLFLOW_TRACKING_URI=sqlite:////tmp/mlflow.db

WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --no-install-project

COPY src ./src
RUN uv sync
COPY scripts ./scripts
COPY tests ./tests
COPY experiments ./experiments
COPY notebooks ./notebooks

# No network is needed, or wanted, from here on.
ENV UV_OFFLINE=1
CMD ["scripts/container-run", "/out"]
