using System.Text.Json;
using System.Text.Json.Serialization;

namespace __NAME__.Api.Contracts;

// JSON Schema treats 5.0 as a valid integer; System.Text.Json does not by default.
public sealed class WholeNumberConverter : JsonConverter<int>
{
    public override int Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options) =>
        reader.TokenType == JsonTokenType.Number && reader.TryGetDecimal(out var n)
        && n == decimal.Truncate(n) && n is >= int.MinValue and <= int.MaxValue
            ? (int)n
            : throw new JsonException("Expected a whole number.");

    public override void Write(Utf8JsonWriter writer, int value, JsonSerializerOptions options) =>
        writer.WriteNumberValue(value);
}
