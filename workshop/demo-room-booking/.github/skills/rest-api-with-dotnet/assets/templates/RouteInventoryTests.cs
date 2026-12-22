using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;

namespace __NAME__.Api.Tests;

// The running routes must equal the contract. Expects block-style YAML with 2-space indentation
// and paths that include any prefix (no path prefix in `servers`). Adjust Prefix if needed.
public sealed class RouteInventoryTests
{
    private const string Prefix = "/api";

    [Fact]
    public void Running_routes_match_the_contract()
    {
        using var factory = new WebApplicationFactory<Program>();
        factory.CreateClient();

        static string Normalize(string route) =>
            Regex.Replace(route, @"\{([^}:?]+)[^}]*\}", "{$1}").TrimEnd('/');

        var running = factory.Services.GetRequiredService<EndpointDataSource>().Endpoints
            .OfType<RouteEndpoint>()
            .Where(e => e.RoutePattern.RawText!.StartsWith(Prefix))
            .SelectMany(e => e.Metadata.GetMetadata<HttpMethodMetadata>()!.HttpMethods
                .Select(m => $"{m} {Normalize(e.RoutePattern.RawText!)}"))
            .Order().ToList();

        var documented = new List<string>();
        var path = "";
        foreach (var line in File.ReadLines(ContractPath()))
        {
            if (Regex.Match(line, @"^  (/\S*):\s*$") is { Success: true } p) path = p.Groups[1].Value;
            else if (Regex.Match(line, @"^\S") is { Success: true }) path = "";
            else if (path.StartsWith(Prefix)
                     && Regex.Match(line, @"^    (get|post|put|patch|delete):\s*$") is { Success: true } m)
                documented.Add($"{m.Groups[1].Value.ToUpperInvariant()} {path}");
        }

        Assert.NotEmpty(documented);
        Assert.Equal(string.Join("\n", documented.Order()), string.Join("\n", running));
    }

    private static string ContractPath()
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var file = Path.Combine(dir.FullName, "api", "openapi.yaml");
            if (File.Exists(file)) return file;
        }
        throw new FileNotFoundException("api/openapi.yaml");
    }
}
