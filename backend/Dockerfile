FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .

COPY wheels/ /wheels/

RUN pip install \
    --no-index \
    --find-links=/wheels \
    -r requirements.txt \
    && rm -rf /wheels

COPY app/ ./app/

RUN useradd --create-home appuser

USER appuser

EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]