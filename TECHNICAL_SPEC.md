# Technical Specification - Blazor WebAssembly + ASP.NET Core API

## 1. Project Configuration

### 1.1 Solution File Structure

```xml
Microsoft Visual Studio Solution File, Format Version 12.00
Project("{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}") = "HelloWorldBlazor.Client", "src\HelloWorldBlazor.Client\HelloWorldBlazor.Client.csproj"
Project("{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}") = "HelloWorldBlazor.Api", "src\HelloWorldBlazor.Api\HelloWorldBlazor.Api.csproj"
Project("{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}") = "HelloWorldBlazor.Shared", "src\HelloWorldBlazor.Shared\HelloWorldBlazor.Shared.csproj"
```

### 1.2 Project Files

#### HelloWorldBlazor.Shared.csproj
```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
```

#### HelloWorldBlazor.Api.csproj
```xml
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
  
  <ItemGroup>
    <PackageReference Include="Swashbuckle.AspNetCore" Version="6.5.0" />
  </ItemGroup>
  
  <ItemGroup>
    <ProjectReference Include="..\HelloWorldBlazor.Shared\HelloWorldBlazor.Shared.csproj" />
  </ItemGroup>
</Project>
```

#### HelloWorldBlazor.Client.csproj
```xml
<Project Sdk="Microsoft.NET.Sdk.BlazorWebAssembly">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
  
  <ItemGroup>
    <PackageReference Include="Microsoft.AspNetCore.Components.WebAssembly" Version="8.0.0" />
    <PackageReference Include="Microsoft.AspNetCore.Components.WebAssembly.DevServer" Version="8.0.0" />
  </ItemGroup>
  
  <ItemGroup>
    <ProjectReference Include="..\HelloWorldBlazor.Shared\HelloWorldBlazor.Shared.csproj" />
  </ItemGroup>
</Project>
```

## 2. Shared Models Implementation

### 2.1 HelloWorldMessage.cs
```csharp
namespace HelloWorldBlazor.Shared.Models;

/// <summary>
/// Represents a hello world message with metadata
/// </summary>
public class HelloWorldMessage
{
    /// <summary>
    /// The greeting message
    /// </summary>
    public string Message { get; set; } = string.Empty;
    
    /// <summary>
    /// Language code (e.g., "en", "es", "fr")
    /// </summary>
    public string Language { get; set; } = "en";
    
    /// <summary>
    /// Timestamp when message was generated
    /// </summary>
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
    
    /// <summary>
    /// Optional recipient name
    /// </summary>
    public string? RecipientName { get; set; }
}
```

### 2.2 GreetingRequest.cs
```csharp
namespace HelloWorldBlazor.Shared.Models;

/// <summary>
/// Request model for personalized greetings
/// </summary>
public class GreetingRequest
{
    /// <summary>
    /// Name of the person to greet
    /// </summary>
    public string Name { get; set; } = string.Empty;
    
    /// <summary>
    /// Preferred language for greeting
    /// </summary>
    public string Language { get; set; } = "en";
    
    /// <summary>
    /// Include timestamp in response
    /// </summary>
    public bool IncludeTimestamp { get; set; } = true;
}
```

## 3. API Implementation

### 3.1 Program.cs (API)
```csharp
var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Configure CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowBlazorClient", policy =>
    {
        policy.WithOrigins("https://localhost:7002", "http://localhost:5002")
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

// Configure middleware
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseCors("AllowBlazorClient");
app.UseAuthorization();
app.MapControllers();

app.Run();
```

### 3.2 HelloWorldController.cs
```csharp
using Microsoft.AspNetCore.Mvc;
using HelloWorldBlazor.Shared.Models;

namespace HelloWorldBlazor.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class HelloWorldController : ControllerBase
{
    private readonly ILogger<HelloWorldController> _logger;
    
    private static readonly Dictionary<string, string> Greetings = new()
    {
        { "en", "Hello, World!" },
        { "es", "¡Hola, Mundo!" },
        { "fr", "Bonjour, le Monde!" },
        { "de", "Hallo, Welt!" },
        { "it", "Ciao, Mondo!" },
        { "ja", "こんにちは、世界！" },
        { "zh", "你好，世界！" }
    };

    public HelloWorldController(ILogger<HelloWorldController> logger)
    {
        _logger = logger;
    }

    /// <summary>
    /// Get basic hello world message
    /// </summary>
    [HttpGet]
    public ActionResult<HelloWorldMessage> Get()
    {
        _logger.LogInformation("Basic hello world requested");
        
        return Ok(new HelloWorldMessage
        {
            Message = "Hello, World!",
            Language = "en",
            Timestamp = DateTime.UtcNow
        });
    }

    /// <summary>
    /// Get random greeting in different language
    /// </summary>
    [HttpGet("random")]
    public ActionResult<HelloWorldMessage> GetRandom()
    {
        var random = new Random();
        var languages = Greetings.Keys.ToArray();
        var randomLanguage = languages[random.Next(languages.Length)];
        
        _logger.LogInformation("Random greeting requested: {Language}", randomLanguage);
        
        return Ok(new HelloWorldMessage
        {
            Message = Greetings[randomLanguage],
            Language = randomLanguage,
            Timestamp = DateTime.UtcNow
        });
    }

    /// <summary>
    /// Get personalized greeting
    /// </summary>
    [HttpPost("greet")]
    public ActionResult<HelloWorldMessage> Greet([FromBody] GreetingRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest("Name is required");
        }

        var greeting = Greetings.GetValueOrDefault(request.Language, Greetings["en"]);
        var personalizedMessage = greeting.Replace("World", request.Name);
        
        _logger.LogInformation("Personalized greeting for {Name} in {Language}", 
            request.Name, request.Language);
        
        return Ok(new HelloWorldMessage
        {
            Message = personalizedMessage,
            Language = request.Language,
            Timestamp = request.IncludeTimestamp ? DateTime.UtcNow : default,
            RecipientName = request.Name
        });
    }

    /// <summary>
    /// Get all available languages
    /// </summary>
    [HttpGet("languages")]
    public ActionResult<Dictionary<string, string>> GetLanguages()
    {
        _logger.LogInformation("Languages list requested");
        return Ok(Greetings);
    }
}
```

### 3.3 appsettings.json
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

## 4. Blazor Client Implementation

### 4.1 Program.cs (Client)
```csharp
using Microsoft.AspNetCore.Components.Web;
using Microsoft.AspNetCore.Components.WebAssembly.Hosting;
using HelloWorldBlazor.Client;
using HelloWorldBlazor.Client.Services;

var builder = WebAssemblyHostBuilder.CreateDefault(args);
builder.RootComponents.Add<App>("#app");
builder.RootComponents.Add<HeadOutlet>("head::after");

// Configure HttpClient with API base address
builder.Services.AddScoped(sp => new HttpClient 
{ 
    BaseAddress = new Uri("https://localhost:7001") 
});

// Register services
builder.Services.AddScoped<HelloWorldService>();

await builder.Build().RunAsync();
```

### 4.2 HelloWorldService.cs
```csharp
using System.Net.Http.Json;
using HelloWorldBlazor.Shared.Models;

namespace HelloWorldBlazor.Client.Services;

public class HelloWorldService
{
    private readonly HttpClient _httpClient;

    public HelloWorldService(HttpClient httpClient)
    {
        _httpClient = httpClient;
    }

    public async Task<HelloWorldMessage?> GetBasicMessageAsync()
    {
        return await _httpClient.GetFromJsonAsync<HelloWorldMessage>("api/helloworld");
    }

    public async Task<HelloWorldMessage?> GetRandomMessageAsync()
    {
        return await _httpClient.GetFromJsonAsync<HelloWorldMessage>("api/helloworld/random");
    }

    public async Task<HelloWorldMessage?> GetPersonalizedMessageAsync(GreetingRequest request)
    {
        var response = await _httpClient.PostAsJsonAsync("api/helloworld/greet", request);
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadFromJsonAsync<HelloWorldMessage>();
    }

    public async Task<Dictionary<string, string>?> GetLanguagesAsync()
    {
        return await _httpClient.GetFromJsonAsync<Dictionary<string, string>>("api/helloworld/languages");
    }
}
```

### 4.3 App.razor
```razor
<Router AppAssembly="@typeof(App).Assembly">
    <Found Context="routeData">
        <RouteView RouteData="@routeData" DefaultLayout="@typeof(MainLayout)" />
        <FocusOnNavigate RouteData="@routeData" Selector="h1" />
    </Found>
    <NotFound>
        <PageTitle>Not found</PageTitle>
        <LayoutView Layout="@typeof(MainLayout)">
            <p role="alert">Sorry, there's nothing at this address.</p>
        </LayoutView>
    </NotFound>
</Router>
```

### 4.4 _Imports.razor
```razor
@using System.Net.Http
@using System.Net.Http.Json
@using Microsoft.AspNetCore.Components.Forms
@using Microsoft.AspNetCore.Components.Routing
@using Microsoft.AspNetCore.Components.Web
@using Microsoft.AspNetCore.Components.Web.Virtualization
@using Microsoft.AspNetCore.Components.WebAssembly.Http
@using Microsoft.JSInterop
@using HelloWorldBlazor.Client
@using HelloWorldBlazor.Client.Shared
@using HelloWorldBlazor.Client.Services
@using HelloWorldBlazor.Shared.Models
```

## 5. Blazor Pages

### 5.1 Index.razor
```razor
@page "/"

<PageTitle>Hello World - Basic</PageTitle>

<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-8">
            <div class="card shadow">
                <div class="card-header bg-primary text-white">
                    <h3 class="mb-0">Basic Hello World</h3>
                </div>
                <div class="card-body text-center py-5">
                    <h1 class="display-1 text-primary mb-4">👋</h1>
                    <h2 class="display-4">Hello, World!</h2>
                    <p class="lead text-muted mt-3">
                        Welcome to your Blazor WebAssembly application!
                    </p>
                </div>
            </div>
        </div>
    </div>
</div>
```

### 5.2 Interactive.razor
```razor
@page "/interactive"

<PageTitle>Hello World - Interactive</PageTitle>

<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-8">
            <div class="card shadow">
                <div class="card-header bg-success text-white">
                    <h3 class="mb-0">Interactive Hello World</h3>
                </div>
                <div class="card-body">
                    <div class="mb-3">
                        <label for="nameInput" class="form-label">Enter your name:</label>
                        <input type="text" 
                               class="form-control" 
                               id="nameInput"
                               @bind="name" 
                               @bind:event="oninput"
                               placeholder="Your name here..." />
                    </div>
                    
                    <div class="mb-3">
                        <label for="languageSelect" class="form-label">Select language:</label>
                        <select class="form-select" id="languageSelect" @bind="selectedLanguage">
                            <option value="en">English</option>
                            <option value="es">Spanish</option>
                            <option value="fr">French</option>
                            <option value="de">German</option>
                        </select>
                    </div>
                    
                    <button class="btn btn-success w-100" @onclick="GenerateGreeting">
                        Generate Greeting
                    </button>
                    
                    @if (!string.IsNullOrEmpty(greeting))
                    {
                        <div class="alert alert-success mt-4" role="alert">
                            <h4 class="alert-heading">@greeting</h4>
                            <p class="mb-0">Generated at: @timestamp.ToString("HH:mm:ss")</p>
                        </div>
                    }
                </div>
            </div>
        </div>
    </div>
</div>

@code {
    private string name = string.Empty;
    private string selectedLanguage = "en";
    private string greeting = string.Empty;
    private DateTime timestamp;

    private void GenerateGreeting()
    {
        var greetings = new Dictionary<string, string>
        {
            { "en", "Hello" },
            { "es", "Hola" },
            { "fr", "Bonjour" },
            { "de", "Hallo" }
        };

        var greetingWord = greetings[selectedLanguage];
        greeting = string.IsNullOrWhiteSpace(name) 
            ? $"{greetingWord}, World!" 
            : $"{greetingWord}, {name}!";
        
        timestamp = DateTime.Now;
    }
}
```

### 5.3 ApiDemo.razor
```razor
@page "/api-demo"
@inject HelloWorldService HelloWorldService

<PageTitle>Hello World - API Demo</PageTitle>

<div class="container mt-5">
    <div class="row">
        <div class="col-md-12">
            <div class="card shadow mb-4">
                <div class="card-header bg-info text-white">
                    <h3 class="mb-0">API-Fetched Hello World</h3>
                </div>
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-4">
                            <button class="btn btn-primary w-100" @onclick="FetchBasicMessage" disabled="@isLoading">
                                @if (isLoading && currentAction == "basic")
                                {
                                    <span class="spinner-border spinner-border-sm me-2"></span>
                                }
                                Get Basic Message
                            </button>
                        </div>
                        
                        <div class="col-md-4">
                            <button class="btn btn-warning w-100" @onclick="FetchRandomMessage" disabled="@isLoading">
                                @if (isLoading && currentAction == "random")
                                {
                                    <span class="spinner-border spinner-border-sm me-2"></span>
                                }
                                Get Random Language
                            </button>
                        </div>
                        
                        <div class="col-md-4">
                            <button class="btn btn-success w-100" @onclick="FetchPersonalizedMessage" disabled="@isLoading">
                                @if (isLoading && currentAction == "personalized")
                                {
                                    <span class="spinner-border spinner-border-sm me-2"></span>
                                }
                                Get Personalized
                            </button>
                        </div>
                    </div>

                    @if (errorMessage != null)
                    {
                        <div class="alert alert-danger mt-4" role="alert">
                            <strong>Error:</strong> @errorMessage
                        </div>
                    }

                    @if (message != null)
                    {
                        <div class="card mt-4 border-info">
                            <div class="card-body">
                                <h4 class="card-title">@message.Message</h4>
                                <p class="card-text">
                                    <strong>Language:</strong> @message.Language<br />
                                    <strong>Timestamp:</strong> @message.Timestamp.ToString("yyyy-MM-dd HH:mm:ss")<br />
                                    @if (!string.IsNullOrEmpty(message.RecipientName))
                                    {
                                        <strong>Recipient:</strong> @message.RecipientName
                                    }
                                </p>
                            </div>
                        </div>
                    }
                </div>
            </div>
        </div>
    </div>
</div>

@code {
    private HelloWorldMessage? message;
    private string? errorMessage;
    private bool isLoading = false;
    private string currentAction = string.Empty;

    private async Task FetchBasicMessage()
    {
        await ExecuteApiCall("basic", async () =>
        {
            message = await HelloWorldService.GetBasicMessageAsync();
        });
    }

    private async Task FetchRandomMessage()
    {
        await ExecuteApiCall("random", async () =>
        {
            message = await HelloWorldService.GetRandomMessageAsync();
        });
    }

    private async Task FetchPersonalizedMessage()
    {
        await ExecuteApiCall("personalized", async () =>
        {
            var request = new GreetingRequest
            {
                Name = "Blazor Developer",
                Language = "en",
                IncludeTimestamp = true
            };
            message = await HelloWorldService.GetPersonalizedMessageAsync(request);
        });
    }

    private async Task ExecuteApiCall(string action, Func<Task> apiCall)
    {
        isLoading = true;
        currentAction = action;
        errorMessage = null;
        
        try
        {
            await apiCall();
        }
        catch (Exception ex)
        {
            errorMessage = ex.Message;
            message = null;
        }
        finally
        {
            isLoading = false;
            currentAction = string.Empty;
        }
    }
}
```

## 6. Layout Components

### 6.1 MainLayout.razor
```razor
@inherits LayoutComponentBase

<div class="page">
    <div class="sidebar">
        <NavMenu />
    </div>

    <main>
        <div class="top-row px-4">
            <a href="https://docs.microsoft.com/aspnet/" target="_blank">About</a>
        </div>

        <article class="content px-4">
            @Body
        </article>
    </main>
</div>
```

### 6.2 NavMenu.razor
```razor
<div class="top-row ps-3 navbar navbar-dark">
    <div class="container-fluid">
        <a class="navbar-brand" href="">HelloWorld Blazor</a>
        <button title="Navigation menu" class="navbar-toggler" @onclick="ToggleNavMenu">
            <span class="navbar-toggler-icon"></span>
        </button>
    </div>
</div>

<div class="@NavMenuCssClass nav-scrollable" @onclick="ToggleNavMenu">
    <nav class="flex-column">
        <div class="nav-item px-3">
            <NavLink class="nav-link" href="" Match="NavLinkMatch.All">
                <span class="oi oi-home" aria-hidden="true"></span> Basic
            </NavLink>
        </div>
        <div class="nav-item px-3">
            <NavLink class="nav-link" href="interactive">
                <span class="oi oi-pencil" aria-hidden="true"></span> Interactive
            </NavLink>
        </div>
        <div class="nav-item px-3">
            <NavLink class="nav-link" href="api-demo">
                <span class="oi oi-cloud-download" aria-hidden="true"></span> API Demo
            </NavLink>
        </div>
        <div class="nav-item px-3">
            <NavLink class="nav-link" href="counter">
                <span class="oi oi-plus" aria-hidden="true"></span> Counter
            </NavLink>
        </div>
    </nav>
</div>

@code {
    private bool collapseNavMenu = true;

    private string? NavMenuCssClass => collapseNavMenu ? "collapse" : null;

    private void ToggleNavMenu()
    {
        collapseNavMenu = !collapseNavMenu;
    }
}
```

## 7. Launch Settings

### 7.1 launchSettings.json (API)
```json
{
  "profiles": {
    "https": {
      "commandName": "Project",
      "dotnetRunMessages": true,
      "launchBrowser": true,
      "launchUrl": "swagger",
      "applicationUrl": "https://localhost:7001;http://localhost:5001",
      "environmentVariables": {
        "ASPNETCORE_ENVIRONMENT": "Development"
      }
    }
  }
}
```

### 7.2 launchSettings.json (Client)
```json
{
  "profiles": {
    "https": {
      "commandName": "Project",
      "dotnetRunMessages": true,
      "launchBrowser": true,
      "inspectUri": "{wsProtocol}://{url.hostname}:{url.port}/_framework/debug/ws-proxy?browser={browserInspectUri}",
      "applicationUrl": "https://localhost:7002;http://localhost:5002",
      "environmentVariables": {
        "ASPNETCORE_ENVIRONMENT": "Development"
      }
    }
  }
}
```

## 8. Testing Checklist

- [ ] API endpoints return correct data
- [ ] CORS is properly configured
- [ ] Blazor client can communicate with API
- [ ] All pages render correctly
- [ ] Navigation works between pages
- [ ] Interactive components respond to user input
- [ ] Error handling displays appropriate messages
- [ ] Loading states show during API calls
- [ ] Swagger documentation is accessible
- [ ] Both projects can run simultaneously

## 9. Common Issues and Solutions

### Issue: CORS errors
**Solution**: Ensure API CORS policy includes client URL and both projects are running

### Issue: API not found
**Solution**: Verify HttpClient BaseAddress matches API URL in launchSettings.json

### Issue: Null reference exceptions
**Solution**: Add null checks and use nullable reference types

### Issue: Build errors
**Solution**: Ensure all project references are correct and NuGet packages are restored