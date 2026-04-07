FROM quay.io/jupyter/scipy-notebook:latest

# Install extra packages needed for the Agent Builder training notebooks
USER root

RUN pip install --quiet --no-cache-dir \
    "elasticsearch>=9,<10" \
    requests \
    python-dotenv \
    tqdm \
    rich \
    httpx \
    pydantic \
    tabulate

# Back to the default jupyter user
USER ${NB_UID}

WORKDIR /home/jovyan
