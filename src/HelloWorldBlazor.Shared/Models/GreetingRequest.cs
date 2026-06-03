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

// Made with Bob
