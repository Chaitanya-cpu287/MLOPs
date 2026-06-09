# MLOps Batch Job — Technical Assessment

A minimal, reproducible MLOps-style batch pipeline that computes a rolling-mean signal on OHLCV close-price data.

---

## Project Overview

| File | Purpose |
|------|---------|
| `run.py` | Main pipeline script |
| `config.yaml` | Job configuration (seed, window, version) |
| `data.csv` | 10,000-row OHLCV dataset |
| `requirements.txt` | Python dependencies |
| `Dockerfile` | Container definition |
| `metrics.json` | Sample output from a successful run |
| `run.log` | Sample log from a successful run |

**Pipeline steps:**
1. Load & validate `config.yaml`
2. Set deterministic NumPy seed
3. Load & validate `data.csv`
4. Compute rolling mean on `close` (window from config)
5. Generate binary signal (`1` if `close > rolling_mean`, else `0`)
6. Write `metrics.json` and `run.log`

---

## Local Setup

**Requirements:** Python 3.9+

```bash
# (Recommended) create a virtual environment
python -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

---

## Local Execution

```bash
python run.py --input data.csv --config config.yaml --output metrics.json --log-file run.log
```

After a successful run you will find:
- `metrics.json` — structured metrics output
- `run.log` — detailed execution log

---

## Docker Build

```bash
docker build -t mlops-task .
```

---

## Docker Run

```bash
docker run --rm mlops-task
```

The container:
- Bundles `data.csv` and `config.yaml`
- Runs the pipeline automatically
- Prints the final `metrics.json` to **stdout**
- Writes `metrics.json` and `run.log` inside `/app/`
- Exits `0` on success, non-zero on failure

---

## Example metrics.json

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

### Error output format

```json
{
  "version": "v1",
  "status": "error",
  "error_message": "Input file not found: data.csv"
}
```

---

## Configuration Reference

```yaml
seed: 42       # NumPy random seed for reproducibility
window: 5      # Rolling mean window size (positive integer)
version: "v1"  # Pipeline version tag (string)
```

---

## Design Notes

- **Rolling mean NaN handling:** The first `window - 1` rows produce NaN rolling means. Those rows are counted in `rows_processed` but excluded from signal computation and `signal_rate` calculation. This is consistent and logged explicitly.
- **Determinism:** `numpy.random.seed(seed)` is set immediately after config validation, before any data processing.
- **Error safety:** `metrics.json` is **always written** — on both success and error paths — so downstream consumers always have a parseable status file.
- **No hardcoded paths:** All file paths come exclusively from CLI arguments.
