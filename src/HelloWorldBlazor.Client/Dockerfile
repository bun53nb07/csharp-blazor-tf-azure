# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy project files
COPY ["HelloWorldBlazor.Client/HelloWorldBlazor.Client.csproj", "HelloWorldBlazor.Client/"]
COPY ["HelloWorldBlazor.Shared/HelloWorldBlazor.Shared.csproj", "HelloWorldBlazor.Shared/"]

# Restore dependencies
RUN dotnet restore "HelloWorldBlazor.Client/HelloWorldBlazor.Client.csproj"

# Copy all source files
COPY . .

# Build and publish the application
WORKDIR "/src/HelloWorldBlazor.Client"
RUN dotnet publish "HelloWorldBlazor.Client.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage - use nginx to serve the static files
FROM nginx:alpine AS final
WORKDIR /usr/share/nginx/html

# Copy published Blazor WASM files
COPY --from=build /app/publish/wwwroot .

# Copy custom nginx configuration
COPY ["HelloWorldBlazor.Client/nginx.conf", "/etc/nginx/nginx.conf"]

EXPOSE 80

# Made with Bob
