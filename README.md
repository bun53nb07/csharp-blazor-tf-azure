# Blazor WebAssembly + ASP.NET Core API - Hello World

A comprehensive full-stack C# application demonstrating Blazor WebAssembly with an ASP.NET Core Web API backend. This project showcases multiple "Hello World" implementations with increasing complexity, from basic static content to interactive API-driven components.

## 🎯 Project Overview

This solution demonstrates:
- **Blazor WebAssembly** - Client-side SPA running in the browser
- **ASP.NET Core Web API** - RESTful backend service
- **Shared Models** - Common DTOs between client and server
- **Modern C# Features** - Async/await, nullable reference types, dependency injection
- **Best Practices** - CORS configuration, error handling, loading states

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Browser (Client)                          │
│  ┌────────────────────────────────────────────────────┐     │
│  │         Blazor WebAssembly Application             │     │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────────┐    │     │
│  │  │  Pages   │  │ Services │  │  Components  │    │     │
│  │  └──────────┘  └──────────┘  └──────────────┘    │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ HTTPS/JSON
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    Server (Backend)                          │
│  ┌────────────────────────────────────────────────────┐     │
│  │         ASP.NET Core Web API                       │     │
│  │  ┌──────────────┐  ┌──────────────────────┐      │     │
│  │  │ Controllers  │  │  Business Logic      │      │     │
│  │  └──────────────┘  └──────────────────────┘      │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Project Structure

```
HelloWorldBlazor/
├── HelloWorldBlazor.sln                    # Solution file
├── README.md                               # This file
├── PLAN.md                                 # Detailed project plan
├── TECHNICAL_SPEC.md                       # Technical specifications
│
├── src/
│   ├── HelloWorldBlazor.Client/            # Blazor WebAssembly
│   │   ├── Pages/
│   │   │   ├── Index.razor                 # Basic Hello World
│   │   │   ├── Interactive.razor           # Interactive demo
│   │   │   ├── ApiDemo.razor              # API integration
│   │   │   └── Counter.razor              # Counter example
│   │   ├── Shared/
│   │   │   ├── MainLayout.razor           # Main layout
│   │   │   └── NavMenu.razor              # Navigation menu
│   │   ├── Services/
│   │   │   └── HelloWorldService.cs       # API client service
│   │   ├── wwwroot/                       # Static assets
│   │   ├── App.razor                      # Root component
│   │   ├── Program.cs                     # Entry point
│   │   └── _Imports.razor                 # Global imports
│   │
│   ├── HelloWorldBlazor.Api/               # ASP.NET Core API
│   │   ├── Controllers/
│   │   │   └── HelloWorldController.cs    # API endpoints
│   │   ├── Properties/
│   │   │   └── launchSettings.json        # Launch configuration
│   │   ├── Program.cs                     # API entry point
│   │   └── appsettings.json              # Configuration
│   │
│   └── HelloWorldBlazor.Shared/            # Shared Models
│       ├── Models/
│       │   ├── HelloWorldMessage.cs       # Message DTO
│       │   └── GreetingRequest.cs         # Request DTO
│       └── Interfaces/
│           └── IMessageService.cs         # Service interface
```

## 🚀 Getting Started

### Prerequisites

- [.NET 8.0 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) or later
- IDE: [Visual Studio 2022](https://visualstudio.microsoft.com/), [VS Code](https://code.visualstudio.com/), or [JetBrains Rider](https://www.jetbrains.com/rider/)
- Web browser (Chrome, Edge, Firefox, or Safari)

### Installation

1. **Clone or download the project**
   ```bash
   git clone <repository-url>
   cd HelloWorldBlazor
   ```

2. **Restore NuGet packages**
   ```bash
   dotnet restore
   ```

3. **Build the solution**
   ```bash
   dotnet build
   ```

### Running the Application

#### Option 1: Using Visual Studio 2022

1. Open `HelloWorldBlazor.sln`
2. Right-click the solution → **Set Startup Projects**
3. Select **Multiple startup projects**
4. Set both `HelloWorldBlazor.Api` and `HelloWorldBlazor.Client` to **Start**
5. Press `F5` or click **Start**

#### Option 2: Using VS Code

1. Open the project folder in VS Code
2. Open two terminals:
   
   **Terminal 1 - API:**
   ```bash
   cd src/HelloWorldBlazor.Api
   dotnet run
   ```
   
   **Terminal 2 - Client:**
   ```bash
   cd src/HelloWorldBlazor.Client
   dotnet run
   ```

#### Option 3: Using Command Line

**Terminal 1 - Start API:**
```bash
cd src/HelloWorldBlazor.Api
dotnet run --launch-profile https
```

**Terminal 2 - Start Client:**
```bash
cd src/HelloWorldBlazor.Client
dotnet run --launch-profile https
```

### Accessing the Application

- **Blazor Client**: https://localhost:7002
- **API**: https://localhost:7001
- **Swagger UI**: https://localhost:7001/swagger

## 📱 Features

### 1. Basic Hello World (`/`)
- Simple static "Hello, World!" display
- Demonstrates basic Blazor component structure
- No interactivity or API calls

### 2. Interactive Hello World (`/interactive`)
- Input field for name entry
- Language selection dropdown
- Real-time greeting generation
- Demonstrates:
  - Two-way data binding (`@bind`)
  - Event handling (`@onclick`)
  - Conditional rendering (`@if`)
  - Component state management

### 3. API Demo (`/api-demo`)
- Three API integration examples:
  - **Basic Message**: Fetch simple hello world from API
  - **Random Language**: Get greeting in random language
  - **Personalized**: Send name to API for custom greeting
- Features:
  - Loading spinners during API calls
  - Error handling and display
  - Async/await patterns
  - HTTP client usage

### 4. Counter (`/counter`)
- Classic Blazor counter example
- Increment button
- State management demonstration

## 🔌 API Endpoints

### GET `/api/helloworld`
Returns basic hello world message
```json
{
  "message": "Hello, World!",
  "language": "en",
  "timestamp": "2026-06-02T16:30:00Z",
  "recipientName": null
}
```

### GET `/api/helloworld/random`
Returns greeting in random language
```json
{
  "message": "¡Hola, Mundo!",
  "language": "es",
  "timestamp": "2026-06-02T16:30:00Z",
  "recipientName": null
}
```

### POST `/api/helloworld/greet`
Returns personalized greeting

**Request:**
```json
{
  "name": "John",
  "language": "en",
  "includeTimestamp": true
}
```

**Response:**
```json
{
  "message": "Hello, John!",
  "language": "en",
  "timestamp": "2026-06-02T16:30:00Z",
  "recipientName": "John"
}
```

### GET `/api/helloworld/languages`
Returns all available languages
```json
{
  "en": "Hello, World!",
  "es": "¡Hola, Mundo!",
  "fr": "Bonjour, le Monde!",
  "de": "Hallo, Welt!",
  "it": "Ciao, Mondo!",
  "ja": "こんにちは、世界！",
  "zh": "你好，世界！"
}
```

## 🛠️ Technology Stack

| Component | Technology |
|-----------|-----------|
| Frontend Framework | Blazor WebAssembly |
| Backend Framework | ASP.NET Core Web API |
| Language | C# 12 |
| Runtime | .NET 8.0 |
| UI Framework | Bootstrap 5 |
| API Documentation | Swagger/OpenAPI |
| HTTP Client | HttpClient |
| Dependency Injection | Built-in DI Container |

## 📚 Learning Resources

### Blazor
- [Official Blazor Documentation](https://docs.microsoft.com/aspnet/core/blazor/)
- [Blazor University](https://blazor-university.com/)
- [Awesome Blazor](https://github.com/AdrienTorris/awesome-blazor)

### ASP.NET Core
- [ASP.NET Core Documentation](https://docs.microsoft.com/aspnet/core/)
- [Web API Tutorial](https://docs.microsoft.com/aspnet/core/tutorials/first-web-api)

### C#
- [C# Documentation](https://docs.microsoft.com/dotnet/csharp/)
- [C# Programming Guide](https://docs.microsoft.com/dotnet/csharp/programming-guide/)

## 🔧 Configuration

### API Configuration

Edit `src/HelloWorldBlazor.Api/appsettings.json`:
```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*"
}
```

### Client Configuration

Edit `src/HelloWorldBlazor.Client/Program.cs` to change API URL:
```csharp
builder.Services.AddScoped(sp => new HttpClient 
{ 
    BaseAddress = new Uri("https://localhost:7001") 
});
```

### CORS Configuration

Edit `src/HelloWorldBlazor.Api/Program.cs`:
```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowBlazorClient", policy =>
    {
        policy.WithOrigins("https://localhost:7002", "http://localhost:5002")
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});
```

## 🐛 Troubleshooting

### Issue: CORS Error
**Symptom**: Browser console shows CORS policy error

**Solution**:
1. Ensure API is running on `https://localhost:7001`
2. Verify CORS policy includes client URL
3. Check both projects are running simultaneously

### Issue: API Not Found (404)
**Symptom**: Blazor client shows "Failed to fetch" errors

**Solution**:
1. Verify API is running: Open https://localhost:7001/swagger
2. Check HttpClient BaseAddress in `Program.cs`
3. Ensure API endpoints match service calls

### Issue: Build Errors
**Symptom**: Project won't build

**Solution**:
```bash
# Clean and rebuild
dotnet clean
dotnet restore
dotnet build
```

### Issue: Port Already in Use
**Symptom**: "Address already in use" error

**Solution**:
1. Change ports in `launchSettings.json`
2. Or kill existing process:
   ```bash
   # Windows
   netstat -ano | findstr :7001
   taskkill /PID <process_id> /F
   
   # macOS/Linux
   lsof -ti:7001 | xargs kill -9
   ```

## 🧪 Testing

### Manual Testing Checklist

- [ ] API Swagger UI loads at https://localhost:7001/swagger
- [ ] Blazor client loads at https://localhost:7002
- [ ] Basic page displays "Hello, World!"
- [ ] Interactive page accepts input and generates greetings
- [ ] API Demo page successfully fetches data
- [ ] All navigation links work
- [ ] No console errors in browser
- [ ] API returns correct JSON responses

### Testing API with curl

```bash
# Basic message
curl https://localhost:7001/api/helloworld

# Random message
curl https://localhost:7001/api/helloworld/random

# Personalized message
curl -X POST https://localhost:7001/api/helloworld/greet \
  -H "Content-Type: application/json" \
  -d '{"name":"Developer","language":"en","includeTimestamp":true}'

# Languages
curl https://localhost:7001/api/helloworld/languages
```

## 🚀 Deployment

### Azure App Service

1. **Publish API:**
   ```bash
   cd src/HelloWorldBlazor.Api
   dotnet publish -c Release
   ```

2. **Publish Client:**
   ```bash
   cd src/HelloWorldBlazor.Client
   dotnet publish -c Release
   ```

3. Deploy to Azure App Service using Azure CLI or Visual Studio

### Docker

Create `Dockerfile` for each project and use Docker Compose for orchestration.

## 📝 Next Steps

- [ ] Add authentication (Azure AD, Identity Server)
- [ ] Implement SignalR for real-time updates
- [ ] Add database integration (Entity Framework Core)
- [ ] Create unit and integration tests
- [ ] Add logging (Serilog, Application Insights)
- [ ] Implement caching (Redis, Memory Cache)
- [ ] Add Progressive Web App (PWA) features
- [ ] Implement state management (Fluxor)
- [ ] Add internationalization (i18n)
- [ ] Create CI/CD pipeline

## 📄 License

This project is provided as-is for educational purposes.

## 🤝 Contributing

This is a learning project. Feel free to fork and experiment!

## 📧 Support

For questions or issues:
1. Check the [Troubleshooting](#-troubleshooting) section
2. Review [TECHNICAL_SPEC.md](TECHNICAL_SPEC.md) for implementation details
3. Consult [PLAN.md](PLAN.md) for architecture overview

---

**Happy Coding! 🎉**