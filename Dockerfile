
# ---- Étape 1 : installer les dépendances ----
FROM python:3.12-slim AS builder

WORKDIR /app

# Copier uniquement les dépendances
COPY requirements.txt .

# Installer les dépendances
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---- Étape 2 : image d'exécution ----
FROM python:3.12-slim

WORKDIR /app

# Récupérer les dépendances depuis builder
COPY --from=builder /install /usr/local

# Copier le dossier application
COPY app/ ./app/

# Créer un utilisateur non-root
RUN useradd --create-home --shell /usr/sbin/nologin appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8000

# Lancer Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app.main:app"]

