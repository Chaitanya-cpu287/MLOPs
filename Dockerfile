# ── Base image ──────────────────────────────────────────────────────────────
FROM python:3.9-slim

# ── Working directory inside container ──────────────────────────────────────
WORKDIR /app

# ── Install Python dependencies first (layer-cache friendly) ────────────────
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ── Copy project files ───────────────────────────────────────────────────────
COPY run.py        .
COPY config.yaml   .
COPY data.csv      .

# ── Run the pipeline ─────────────────────────────────────────────────────────
#   • metrics.json and run.log are written to /app (WORKDIR)
#   • Final metrics JSON is printed to stdout
#   • Exit code mirrors success (0) / failure (non-zero)
CMD ["python", "run.py", \
     "--input",    "data.csv", \
     "--config",   "config.yaml", \
     "--output",   "metrics.json", \
     "--log-file", "run.log"]
