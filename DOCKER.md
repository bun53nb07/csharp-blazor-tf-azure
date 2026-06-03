# Docker Deployment Guide

This guide explains how to build and run the Blazor WebAssembly + ASP.NET Core API application using Docker containers.

## 🐳 Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- No need for .NET SDK on your host machine!

## 🚀 Quick Start

### Option 1: Using Docker Compose (Recommended)

Build and run both containers with a single command:

```bash
docker-compose up --build
```

This will:
1. Build the API container
2. Build the Blazor Client container
3. Start both containers
4. Set up networking between them

**Access the application:**
- **Blazor Client**: http://localhost:8080
- **API**: http://localhost:5001
- **API Swagger**: http://localhost:5001/swagger

### Option 2: Build and Run Individually

#### Build the API Container

```bash
docker build -t helloworld-api -f src/HelloWorldBlazor.Api/Dockerfile ./src
```

#### Build the Client Container

```bash
docker build -t helloworld-client -f src/HelloWorldBlazor.Client/Dockerfile ./src
```

#### Run the Containers

```bash
# Create a network
docker network create helloworld-network

# Run API
docker run -d \
  --name helloworld-api \
  --network helloworld-network \
  -p 5001:80 \
  -e ASPNETCORE_ENVIRONMENT=Development \
  helloworld-api

# Run Client
docker run -d \
  --name helloworld-client \
  --network helloworld-network \
  -p 8080:80 \
  helloworld-client
```

## 📋 Docker Commands Reference

### View Running Containers

```bash
docker ps
```

### View Container Logs

```bash
# API logs
docker logs helloworld-api

# Client logs
docker logs helloworld-client

# Follow logs in real-time
docker logs -f helloworld-api
```

### Stop Containers

```bash
# Using docker-compose
docker-compose down

# Individual containers
docker stop helloworld-api helloworld-client
```

### Remove Containers

```bash
# Using docker-compose (removes containers and network)
docker-compose down -v

# Individual containers
docker rm helloworld-api helloworld-client
```

### Rebuild After Code Changes

```bash
# Using docker-compose
docker-compose up --build

# Individual containers
docker build -t helloworld-api -f src/HelloWorldBlazor.Api/Dockerfile ./src
docker build -t helloworld-client -f src/HelloWorldBlazor.Client/Dockerfile ./src
```

## 🔍 Container Details

### API Container

- **Base Image**: `mcr.microsoft.com/dotnet/aspnet:8.0`
- **Build Image**: `mcr.microsoft.com/dotnet/sdk:8.0`
- **Exposed Ports**: 80, 443
- **Mapped Port**: 5001 (host) → 80 (container)

### Client Container

- **Base Image**: `nginx:alpine`
- **Build Image**: `mcr.microsoft.com/dotnet/sdk:8.0`
- **Exposed Port**: 80
- **Mapped Port**: 8080 (host) → 80 (container)

## 🛠️ Troubleshooting

### Issue: Port Already in Use

**Error**: `Bind for 0.0.0.0:8080 failed: port is already allocated`

**Solution**: Change the port mapping in `docker-compose.yml`:

```yaml
services:
  client:
    ports:
      - "8081:80"  # Change 8080 to 8081 or any available port
```

### Issue: Cannot Connect to API

**Error**: Client shows "Failed to fetch" errors

**Solution**: 
1. Ensure both containers are on the same network
2. Update API URL in client configuration to use container name
3. Check CORS settings in API

### Issue: Build Fails

**Error**: Various build errors

**Solution**:
```bash
# Clean up and rebuild
docker-compose down -v
docker system prune -f
docker-compose up --build
```

### Issue: Container Won't Start

**Solution**:
```bash
# Check container logs
docker logs helloworld-api
docker logs helloworld-client

# Inspect container
docker inspect helloworld-api
```

## 📊 Resource Usage

Monitor container resource usage:

```bash
# View resource usage
docker stats

# View specific container
docker stats helloworld-api
```

## 🔒 Security Considerations

### Production Deployment

For production, update the following:

1. **Use HTTPS**: Configure SSL certificates
2. **Environment Variables**: Use secrets management
3. **CORS**: Restrict to specific origins
4. **API Keys**: Implement authentication
5. **Image Scanning**: Scan images for vulnerabilities

### Example Production docker-compose.yml

```yaml
version: '3.8'

services:
  api:
    build:
      context: ./src
      dockerfile: HelloWorldBlazor.Api/Dockerfile
    environment:
      - ASPNETCORE_ENVIRONMENT=Production
      - ASPNETCORE_URLS=https://+:443;http://+:80
      - ASPNETCORE_Kestrel__Certificates__Default__Path=/https/cert.pfx
      - ASPNETCORE_Kestrel__Certificates__Default__Password=${CERT_PASSWORD}
    volumes:
      - ./certs:/https:ro
    ports:
      - "443:443"
      - "80:80"

  client:
    build:
      context: ./src
      dockerfile: HelloWorldBlazor.Client/Dockerfile
    ports:
      - "443:443"
    volumes:
      - ./certs:/etc/nginx/certs:ro
```

## 🚢 Deployment Options

### Deploy to Azure Container Instances

```bash
# Login to Azure
az login

# Create resource group
az group create --name HelloWorldRG --location eastus

# Create container instances
az container create \
  --resource-group HelloWorldRG \
  --name helloworld-api \
  --image helloworld-api \
  --dns-name-label helloworld-api-unique \
  --ports 80

az container create \
  --resource-group HelloWorldRG \
  --name helloworld-client \
  --image helloworld-client \
  --dns-name-label helloworld-client-unique \
  --ports 80
```

### Deploy to Docker Hub

```bash
# Tag images
docker tag helloworld-api yourusername/helloworld-api:latest
docker tag helloworld-client yourusername/helloworld-client:latest

# Push to Docker Hub
docker push yourusername/helloworld-api:latest
docker push yourusername/helloworld-client:latest
```

### Deploy to Kubernetes

Create Kubernetes deployment files:

```yaml
# api-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: helloworld-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: helloworld-api
  template:
    metadata:
      labels:
        app: helloworld-api
    spec:
      containers:
      - name: api
        image: helloworld-api:latest
        ports:
        - containerPort: 80
```

## 📝 Best Practices

1. **Multi-stage Builds**: Use multi-stage builds to reduce image size
2. **Layer Caching**: Order Dockerfile commands to maximize cache usage
3. **Health Checks**: Add health check endpoints
4. **Logging**: Configure proper logging for containers
5. **Monitoring**: Use container monitoring tools
6. **Backups**: Implement backup strategies for data
7. **Updates**: Keep base images updated

## 🎯 Next Steps

- [ ] Add health check endpoints
- [ ] Implement container orchestration (Kubernetes)
- [ ] Set up CI/CD pipeline
- [ ] Add monitoring and logging
- [ ] Configure SSL/TLS certificates
- [ ] Implement secrets management
- [ ] Add database container
- [ ] Set up reverse proxy (Traefik, Nginx)

## 📚 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [ASP.NET Core Docker Images](https://hub.docker.com/_/microsoft-dotnet-aspnet/)
- [.NET SDK Docker Images](https://hub.docker.com/_/microsoft-dotnet-sdk/)
- [Nginx Docker Images](https://hub.docker.com/_/nginx)

---

**Happy Containerizing! 🐳**