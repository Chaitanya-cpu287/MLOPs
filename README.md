# MLOps Batch Pipeline — Reproducible Feature Engineering & Docker Deployment

A minimal, production-grade MLOps batch execution pipeline demonstrating deterministic feature computation, rolling-window signals on time-series telemetry (10,000 OHLCV observations), automated JSON metric logging, and containerized deployment with Docker.

---

## Architecture & Workflow

```
[ config.yaml ] ──┐
                  ├──> [ run.py Engine ] ──> [ Feature Computation ] ──> [ metrics.json ]
[  data.csv   ] ──┘         (Seed: 42)          (Rolling Mean)            [  run.log     ]
```

1. **Config Validation:** Ingests and schema-checks `config.yaml` parameters (`seed`, `window`, `version`).
2. **Reproducibility Guarantee:** Seeds NumPy deterministically before data ingestion.
3. **Data Quality & Validation:** Loads 10,000 rows of OHLCV time-series observations.
4. **Feature Engineering:** Computes dynamic rolling-mean signals across specified time windows with graceful NaN edge-case handling.
5. **Observability & Artifact Emission:** Emits atomic `metrics.json` and diagnostic `run.log` on both success and failure exit pathways.

---

## Repository Structure

| File | Purpose |
| :--- | :--- |
| `run.py` | Main pipeline script with CLI argument parsing |
| `config.yaml` | Job configuration parameters (seed, rolling window, version tag) |
| `data.csv` | 10,000-row OHLCV dataset |
| `requirements.txt` | Python runtime dependencies |
| `Dockerfile` | Containerization specifications for standalone container runs |
| `metrics.json` | Structured metrics artifact from pipeline execution |
| `run.log` | Comprehensive logging artifact with timestamps |
| `.gitignore` | Ignores virtual environments and cache directories |

---

## Local Setup & Execution

### Prerequisites
- Python 3.9+
- Pip / virtualenv

```bash
# Setup virtual environment
python -m venv .venv
# On Windows:
.venv\Scripts\activate
# On Linux/macOS:
source .venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run the batch job
python run.py --input data.csv --config config.yaml --output metrics.json --log-file run.log
```

---

## Containerized Deployment with Docker

```bash
# Build the production image
docker build -t mlops-pipeline .

# Run the batch container
docker run --rm mlops-pipeline
```

The Docker container:
- Bundles `data.csv` and `config.yaml` within an isolated Alpine/Debian Python runtime.
- Executes the pipeline automatically.
- Outputs structured `metrics.json` to stdout and writes persistent artifacts to `/app/`.
- Returns exit code `0` on success or non-zero on failure.

---

## Output Metrics Schema (`metrics.json`)

```json
{
  "version": "v1",
  "rows_processed": 10000,
  "metric": "signal_rate",
  "value": 0.4991,
  "latency_ms": 46,
  "seed": 42,
  "status": "success"
}
```

---

## Design Principles

- **Deterministic Execution:** Eliminates stochastic divergence across runs by locking seeds immediately post-initialization.
- **Fail-Safe Observability:** `metrics.json` is guaranteed to be generated even during unexpected exceptions, providing machine-readable error diagnostics.
- **Parameter Decoupling:** Eliminates hardcoded file paths by exposing CLI flags via `argparse`.
