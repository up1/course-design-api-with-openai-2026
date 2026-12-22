using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;

namespace __NAME__.Api.Contracts;

// By default .NET reads "2030-01-15T09:00:00" as server local time. The contract forbids that.
public sealed partial class OffsetRequiredConverter : JsonConverter<DateTimeOffset>
{
    [GeneratedRegex(@"T.*(Z|[+-]\d{2}:\d{2})$")]
    private static partial Regex HasOffset();

    public override DateTimeOffset Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options) =>
        reader.TokenType == JsonTokenType.String && HasOffset().IsMatch(reader.GetString()!)
        && reader.TryGetDateTimeOffset(out var value)
            ? value
            : throw new JsonException("Expected an RFC 3339 date-time with an offset.");

    public override void Write(Utf8JsonWriter writer, DateTimeOffset value, JsonSerializerOptions options) =>
        writer.WriteStringValue(value);
}
