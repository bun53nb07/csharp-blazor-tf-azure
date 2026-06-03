using Microsoft.AspNetCore.Components.Web;
using Microsoft.AspNetCore.Components.WebAssembly.Hosting;
using HelloWorldBlazor.Client;
using HelloWorldBlazor.Client.Services;

var builder = WebAssemblyHostBuilder.CreateDefault(args);
builder.RootComponents.Add<App>("#app");
builder.RootComponents.Add<HeadOutlet>("head::after");

// Configure HttpClient with API base address
// For Docker: use http://api:80
// For local development: use https://localhost:7001
var apiBaseAddress = builder.Configuration["ApiBaseAddress"] ?? "http://localhost:5001";
builder.Services.AddScoped(sp => new HttpClient 
{ 
    BaseAddress = new Uri(apiBaseAddress)
});

// Register services
builder.Services.AddScoped<HelloWorldService>();

await builder.Build().RunAsync();

// Made with Bob
