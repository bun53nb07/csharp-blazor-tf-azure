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

// Made with Bob
