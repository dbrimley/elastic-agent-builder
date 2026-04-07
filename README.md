# Elastic Agent Builder — Local Training Course

This course teaches you how to build production-grade AI agents using **Elastic Agent Builder**, the agent framework built into Kibana from Elasticsearch 9.2 onwards. Rather than treating AI as a black box, you will learn how to ground agents in your own data — using Elasticsearch as the retrieval and analytics engine and Kibana as the orchestration layer. By the end you will understand not just how to wire things together, but why each piece works the way it does.

The course is structured as ten progressive Jupyter notebooks that run against a fully local stack. You start by getting Elasticsearch, Kibana, and a local Ollama LLM healthy and connected, then build up from first principles: designing index mappings, ingesting sample data, and creating your first search-backed agent tool. From there you explore ES|QL analytics tools — letting an agent answer questions like "which support category has the most open tickets?" by running structured queries rather than guessing — and semantic and hybrid search strategies that make retrieval robust to paraphrasing and synonyms. The later notebooks cover multi-agent architecture, where a router agent delegates to focused specialists, and integration patterns including MCP server exposure (so your tools are accessible from Claude Desktop or any MCP-compatible client), the A2A protocol, and building a reusable Python client wrapper. The final capstone ties everything together into a complete support intelligence system with a Kibana monitoring dashboard.

Throughout the course you will develop an intuition for context engineering — the practice of giving an agent precisely the right information through well-designed tools, rather than stuffing a prompt with raw text. You will see concretely how tool descriptions, index mappings, and system prompts interact to shape agent behaviour, and you will leave with a working system you can adapt to your own data.

## Prerequisites

| Requirement | Notes |
|-------------|-------|
| Docker + Docker Compose | For the Elasticsearch / Kibana / Ollama stack |
| ~16 GB RAM | ES (4 GB) + Kibana (2 GB) + Ollama (6 GB) + Jupyter (2 GB) |
| ~30 GB free disk | Ollama model + Elasticsearch data volumes |
| Python 3.10+ | Only needed for the VS Code path |

---

## Starting the stack

Everything except the Python kernel runs in Docker. Start it once before opening any notebook:

```bash
make up
```

First run downloads images and the Ollama model — allow 3–5 minutes. Check status with:

```bash
make status
```

Wait until all services show `healthy` before running notebooks.

**Useful make targets:**

```
make up            Start all services
make down          Stop services (data is preserved)
make reset         Stop and wipe all data (clean slate)
make logs          Stream all service logs
make status        Show service health + ES cluster health
make open-kibana   Open Kibana in browser (http://localhost:5601)
make open-jupyter  Open Jupyter Lab in browser (http://localhost:8888)
```

Default credentials: `elastic` / `changeme` (configurable in `.env`).

---

## Option A — Run in VS Code

This is the recommended path if you already use VS Code for development.

### 1. Create a virtual environment

```bash
cd /path/to/elastic-agent-builder
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Select the kernel in VS Code

1. Open any `.ipynb` file in VS Code
2. Click the kernel picker in the top-right corner of the notebook editor
3. Choose **Python Environments…** → select `.venv`

VS Code will use this kernel for all notebooks in the workspace.

### 3. Connection settings

The notebooks read connection settings from environment variables. A pre-configured
[`notebooks/.env`](notebooks/.env) file points everything at `localhost`:

```
ES_HOST=http://localhost:9200
KIBANA_HOST=http://localhost:5601
OLLAMA_HOST=http://localhost:11435
```

Each notebook calls `load_dotenv()` at startup to load these automatically —
no manual configuration needed.

> **Note:** `OLLAMA_HOST` uses port `11435` because that is the host-mapped port
> set in `.env`. If you change `OLLAMA_PORT` in `.env`, update `notebooks/.env` too.

### 4. Run the notebooks in order

Open each notebook and run all cells top-to-bottom:

```
notebooks/
├── 01_setup.ipynb          Verify stack health, create LLM connector
├── 02_concepts.ipynb       Architecture and API shape
├── 03_data_ingest.ipynb    Create indices, ingest sample data
├── 04_first_agent.ipynb    Build your first agent
├── 05_esql_tools.ipynb     Analytics tools with ES|QL
├── 06_search_tools.ipynb   BM25, semantic, and hybrid search
├── 07_multi_agent.ipynb    Router + specialist agent pattern
├── 08_mcp.ipynb            MCP server exposure for Claude Desktop
├── 09_integrations.ipynb   REST API, A2A, Python client
└── 10_capstone.ipynb       Full production support intelligence system
```

State is persisted between notebooks via `notebooks/.course_config.json`,
which is created automatically when you run Module 01.

---

## Option B — Run via Jupyter Lab (browser)

The docker-compose stack includes a pre-configured Jupyter Lab server with all
dependencies already installed. No local Python setup required.

### 1. Start the stack

```bash
make up
```

### 2. Open Jupyter Lab

```bash
make open-jupyter
```

Or navigate to **http://localhost:8888** directly. No token or password is required.

### 3. Run the notebooks

The notebooks folder is pre-mounted inside the container. Open any `.ipynb` file
from the file browser on the left and run cells top-to-bottom.

Connection settings are injected automatically by docker-compose — the notebooks
connect to the other containers by service name (`elasticsearch`, `kibana`, `ollama`).

---

## Switching between VS Code and Jupyter Lab

The two approaches share the same notebook files (mounted from `./notebooks`),
so you can switch freely. The only difference is where state is stored:

| | VS Code | Jupyter Lab |
|---|---|---|
| `.course_config.json` location | `notebooks/.course_config.json` | `/home/jovyan/notebooks/.course_config.json` |
| Kernel | Local `.venv` | Container's built-in Python |
| Connection settings | `notebooks/.env` (localhost) | docker-compose env vars (container hostnames) |

If you switch approaches mid-course, re-run the setup cell in the current notebook
to regenerate the config for the new environment.

---

## Configuration

Stack settings live in `.env` at the project root. The defaults work out of the box:

```bash
# Key settings
STACK_VERSION=9.2.0
ELASTIC_PASSWORD=changeme
OLLAMA_MODEL=llama3.2:3b   # change for a different model (must support tool calling)
OLLAMA_PORT=11435
```

**Changing the Ollama model:** update `OLLAMA_MODEL` in `.env`, then:

```bash
make down
make up          # re-pulls the new model on first start
```

Recommended models (tool-calling capable):

| Model | Size | Notes |
|-------|------|-------|
| `llama3.2:3b` | ~2 GB | Default. Fastest, good for 8 GB RAM |
| `llama3.1:8b` | ~5 GB | Better reasoning, recommended for 16 GB+ |
| `qwen2.5:7b` | ~4 GB | Excellent tool calling |
| `mistral:7b` | ~4 GB | Solid alternative |

---

## Troubleshooting

**Elasticsearch not healthy after 5 minutes**
```bash
make logs-es
```
Most commonly a memory issue — reduce `ES_HEAP` and `ES_MEM_LIMIT` in `.env`.

**Kibana shows "not yet available"**
Kibana depends on ES being healthy first. Give it another 2–3 minutes or check:
```bash
make logs-kibana
```

**Ollama model not found**
The model may still be downloading. Check:
```bash
make logs-ollama
```
Re-trigger a model pull with `make pull-model`.

**VS Code: `ModuleNotFoundError`**
Ensure the `.venv` kernel is selected (not the system Python) and that
`pip install -r requirements.txt` completed without errors.

**VS Code: connection refused to localhost:9200**
The Docker stack must be running (`make up`) and ES must be healthy (`make status`).

**`elasticsearch` version mismatch warning**
The `requirements.txt` and Jupyter Dockerfile both pin `elasticsearch>=9,<10`
to match the ES 9.2 cluster. If you see a version warning, reinstall:
```bash
pip install --upgrade "elasticsearch>=9,<10"
```
