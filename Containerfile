# Etapa 1: instala las dependencias en un entorno virtual aislado.
FROM python:3.11-slim AS construccion

WORKDIR /app  

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt


# Etapa 2: imagen final, solo con el entorno instalado y el codigo.
FROM python:3.11-slim

WORKDIR /app

COPY --from=construccion /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONPATH=/app/src \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1   

COPY src/ ./src/
COPY datos/ ./datos/

RUN useradd --create-home aula && chown -R aula /app
USER aula

# Commit con el que se construye la imagen; /salud lo devuelve.
ARG AULA_VERSION=desarrollo
ENV AULA_VERSION=$AULA_VERSION

EXPOSE 8000

# Render indica el puerto en PORT; sin esa variable se usa el 8000.
CMD exec python -m uvicorn aula.api.app:app --host 0.0.0.0 --port ${PORT:-8000}
