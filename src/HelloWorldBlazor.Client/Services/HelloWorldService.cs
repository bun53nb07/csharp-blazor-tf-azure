using System.Net.Http.Json;
using HelloWorldBlazor.Shared.Models;

namespace HelloWorldBlazor.Client.Services;

/// <summary>
/// Service for communicating with the HelloWorld API
/// </summary>
public class HelloWorldService
{
    private readonly HttpClient _httpClient;
    private readonly ILogger<HelloWorldService> _logger;

    public HelloWorldService(HttpClient httpClient, ILogger<HelloWorldService> logger)
    {
        _httpClient = httpClient;
        _logger = logger;
    }

    /// <summary>
    /// Get basic hello world message from API
    /// </summary>
    public async Task<HelloWorldMessage?> GetBasicMessageAsync()
    {
        try
        {
            _logger.LogInformation("Fetching basic message from API");
            return await _httpClient.GetFromJsonAsync<HelloWorldMessage>("api/helloworld");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching basic message");
            throw;
        }
    }

    /// <summary>
    /// Get random language greeting from API
    /// </summary>
    public async Task<HelloWorldMessage?> GetRandomMessageAsync()
    {
        try
        {
            _logger.LogInformation("Fetching random message from API");
            return await _httpClient.GetFromJsonAsync<HelloWorldMessage>("api/helloworld/random");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching random message");
            throw;
        }
    }

    /// <summary>
    /// Get personalized greeting from API
    /// </summary>
    public async Task<HelloWorldMessage?> GetPersonalizedMessageAsync(GreetingRequest request)
    {
        try
        {
            _logger.LogInformation("Fetching personalized message for {Name}", request.Name);
            var response = await _httpClient.PostAsJsonAsync("api/helloworld/greet", request);
            response.EnsureSuccessStatusCode();
            return await response.Content.ReadFromJsonAsync<HelloWorldMessage>();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching personalized message");
            throw;
        }
    }

    /// <summary>
    /// Get all available languages from API
    /// </summary>
    public async Task<Dictionary<string, string>?> GetLanguagesAsync()
    {
        try
        {
            _logger.LogInformation("Fetching languages from API");
            return await _httpClient.GetFromJsonAsync<Dictionary<string, string>>("api/helloworld/languages");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching languages");
            throw;
        }
    }

    /// <summary>
    /// Get greeting in specific language from API
    /// </summary>
    public async Task<HelloWorldMessage?> GetMessageByLanguageAsync(string language)
    {
        try
        {
            _logger.LogInformation("Fetching message in language: {Language}", language);
            return await _httpClient.GetFromJsonAsync<HelloWorldMessage>($"api/helloworld/language/{language}");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching message for language {Language}", language);
            throw;
        }
    }
}

// Made with Bob
