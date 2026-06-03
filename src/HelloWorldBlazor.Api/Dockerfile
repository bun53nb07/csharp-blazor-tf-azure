# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy project files
COPY ["HelloWorldBlazor.Api/HelloWorldBlazor.Api.csproj", "HelloWorldBlazor.Api/"]
COPY ["HelloWorldBlazor.Shared/HelloWorldBlazor.Shared.csproj", "HelloWorldBlazor.Shared/"]

# Restore dependencies
RUN dotnet restore "HelloWorldBlazor.Api/HelloWorldBlazor.Api.csproj"

# Copy all source files
COPY . .

# Build the application
WORKDIR "/src/HelloWorldBlazor.Api"
RUN dotnet build "HelloWorldBlazor.Api.csproj" -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish "HelloWorldBlazor.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
EXPOSE 80
EXPOSE 443

COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HelloWorldBlazor.Api.dll"]

# Made with Bob
