FROM python:3.10-slim

# ---------- ARG FIRST ----------
ARG DJANGO_ENV=production

ENV DJANGO_ENV=${DJANGO_ENV} \
    PYTHONFAULTHANDLER=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONHASHSEED=random \
    PIP_DISABLE_PIP_VERSION_CHECK=on \
    PIP_DEFAULT_TIMEOUT=100 \
    POETRY_VERSION=1.8.0 \
    POETRY_VIRTUALENVS_CREATE=false \
    POETRY_CACHE_DIR=/var/cache/pypoetry \
    PIP_NO_BUILD_ISOLATION=1

# ---------- SYSTEM DEPENDENCIES ----------
RUN apt-get update --fix-missing && \
    apt-get install --no-install-recommends -y \
        build-essential \
        libxslt-dev \
        libxml2-dev \
        libpam-dev \
        libedit-dev \
        libhunspell-dev \
        ffmpeg \
        libpoppler-cpp-dev \
        pkg-config \
        poppler-utils \
        pandoc \
        libreoffice \
        libgl1 \
        libglib2.0-0 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /ai_home

# ---------- COPY DEP FILES FIRST (CACHE OPTIMIZATION) ----------
COPY pyproject.toml poetry.lock ./

# ---------- INSTALL POETRY ----------
RUN pip install poetry==$POETRY_VERSION

# ⭐⭐⭐ CRITICAL FIX
RUN pip install --upgrade pip wheel setuptools==70.0.0

# ⭐ Fix legacy dependency
RUN pip install --no-build-isolation editdistpy==0.1.4

# ---------- POETRY CONFIG ----------
RUN poetry config virtualenvs.create false
RUN poetry config installer.max-workers 10

# ---------- INSTALL PROJECT ----------
RUN poetry install --no-interaction --no-ansi -vv

# ---------- NLP DATA ----------
RUN python -c "import nltk; \
nltk.download('punkt'); \
nltk.download('stopwords'); \
nltk.download('wordnet')"

# ---------- COPY SOURCE ----------
COPY . .

EXPOSE 8000
