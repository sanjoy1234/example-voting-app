FROM python:3.12-slim AS builder
WORKDIR /build
COPY src/vote/requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt
COPY src/vote/ .

FROM python:3.12-slim AS runtime
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
COPY --from=builder /install /usr/local
COPY --from=builder /build /app
RUN useradd --system --uid 10001 app
USER 10001
EXPOSE 80
CMD ["gunicorn","app:app","-b","0.0.0.0:80","--workers","4","--access-logfile","-"]
