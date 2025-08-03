# Hello World Test Container

A simple test container for Railway deployment.

## Local Testing

Build and run locally:
```bash
docker build -t hello-world .
docker run -p 8080:8080 hello-world
```

Then visit http://localhost:8080

## Railway Deployment

This container is configured to deploy on Railway with automatic port detection.