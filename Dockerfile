# La imagen base viene de ECR Public para evitar los límites de descarga de Docker Hub en CodeBuild.
FROM public.ecr.aws/docker/library/python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app
# VERSION lo genera el buildspec (SHA corto del commit); el comodín evita fallar en un build local sin él.
COPY application.py VERSION* ./

EXPOSE 5000

# El agente de New Relic se configura solo por variables de entorno (NEW_RELIC_LICENSE_KEY,
# NEW_RELIC_APP_NAME, ...). Sin la llave el agente no reporta, pero la app arranca igual.
ENV NEW_RELIC_LOG=stdout \
    NEW_RELIC_DISTRIBUTED_TRACING_ENABLED=true \
    NEW_RELIC_APPLICATION_LOGGING_FORWARDING_ENABLED=true

# init-db crea las tablas si no existen (idempotente), como hacía .ebextensions en Beanstalk.
# newrelic-admin instrumenta gunicorn/Flask/psycopg sin cambios en el código de la app.
CMD ["sh", "-c", "flask --app application init-db && exec newrelic-admin run-program gunicorn --bind 0.0.0.0:5000 application:application"]
