using Microsoft.AspNetCore.Mvc;
using HelloWorldBlazor.Shared.Models;

namespace HelloWorldBlazor.Api.Controllers;

/// <summary>
/// Controller for Hello World operations
/// </summary>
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
        { "zh", "你好，世界！" },
        { "pt", "Olá, Mundo!" },
        { "ru", "Привет, мир!" },
        { "ar", "مرحبا بالعالم!" }
    };

    public HelloWorldController(ILogger<HelloWorldController> logger)
    {
        _logger = logger;
    }

    /// <summary>
    /// Get basic hello world message
    /// </summary>
    /// <returns>A hello world message in English</returns>
    [HttpGet]
    [ProducesResponseType(typeof(HelloWorldMessage), StatusCodes.Status200OK)]
    public ActionResult<HelloWorldMessage> Get()
    {
        _logger.LogInformation("Basic hello world requested at {Time}", DateTime.UtcNow);
        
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
    /// <returns>A hello world message in a random language</returns>
    [HttpGet("random")]
    [ProducesResponseType(typeof(HelloWorldMessage), StatusCodes.Status200OK)]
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
    /// <param name="request">The greeting request with name and language</param>
    /// <returns>A personalized hello world message</returns>
    [HttpPost("greet")]
    [ProducesResponseType(typeof(HelloWorldMessage), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public ActionResult<HelloWorldMessage> Greet([FromBody] GreetingRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            _logger.LogWarning("Greet endpoint called with empty name");
            return BadRequest(new { error = "Name is required" });
        }

        var greeting = Greetings.GetValueOrDefault(request.Language, Greetings["en"]);
        var personalizedMessage = greeting.Replace("World", request.Name).Replace("Mundo", request.Name).Replace("Monde", request.Name).Replace("Welt", request.Name);
        
        _logger.LogInformation("Personalized greeting for {Name} in {Language}", request.Name, request.Language);
        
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
    /// <returns>Dictionary of language codes and their greetings</returns>
    [HttpGet("languages")]
    [ProducesResponseType(typeof(Dictionary<string, string>), StatusCodes.Status200OK)]
    public ActionResult<Dictionary<string, string>> GetLanguages()
    {
        _logger.LogInformation("Languages list requested");
        return Ok(Greetings);
    }

    /// <summary>
    /// Get greeting in specific language
    /// </summary>
    /// <param name="language">Language code (e.g., en, es, fr)</param>
    /// <returns>Hello world message in specified language</returns>
    [HttpGet("language/{language}")]
    [ProducesResponseType(typeof(HelloWorldMessage), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public ActionResult<HelloWorldMessage> GetByLanguage(string language)
    {
        if (!Greetings.ContainsKey(language.ToLower()))
        {
            _logger.LogWarning("Unsupported language requested: {Language}", language);
            return NotFound(new { error = $"Language '{language}' is not supported" });
        }

        _logger.LogInformation("Greeting requested in {Language}", language);
        
        return Ok(new HelloWorldMessage
        {
            Message = Greetings[language.ToLower()],
            Language = language.ToLower(),
            Timestamp = DateTime.UtcNow
        });
    }
}

// Made with Bob
