#!/usr/bin/env bash
# Create a new API solution from an OpenAPI file.
# Usage: scaffold.sh <Name> <openapi.yaml> <output-dir>
set -euo pipefail
[ $# -eq 3 ] || { echo "usage: $0 <Name> <openapi.yaml> <output-dir>" >&2; exit 64; }
name=$1 spec=$2 out=$3
[[ $name =~ ^[A-Z][A-Za-z0-9]*$ ]] || { echo "Name must be PascalCase letters and digits" >&2; exit 64; }
[ -f "$spec" ] || { echo "Spec not found: $spec" >&2; exit 66; }
case $spec in *.yaml|*.yml) ;; *) echo "Provide the spec as YAML (convert JSON first)" >&2; exit 65;; esac
[ ! -e "$out" ] || [ -z "$(ls -A "$out")" ] || { echo "Refusing to write into non-empty $out" >&2; exit 73; }
command -v dotnet >/dev/null || { echo ".NET SDK not found" >&2; exit 69; }

tpl="$(cd "$(dirname "$0")/../assets/templates" && pwd)"
spec="$(cd "$(dirname "$spec")" && pwd)/$(basename "$spec")"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
mkdir -p "$out" && cd "$out"

api="src/$name.Api" tests="tests/$name.Api.Tests"
mkdir -p api "$api"/{Contracts,Domain,Endpoints,Security,Properties} "$tests"/{Unit,Integration,Security} .github/workflows
cp "$spec" api/openapi.yaml
render() { sed "s/__NAME__/$name/g" "$tpl/$1" > "$2"; }
render Program.cs "$api/Program.cs"
render OffsetRequiredConverter.cs "$api/Contracts/OffsetRequiredConverter.cs"
render WholeNumberConverter.cs "$api/Contracts/WholeNumberConverter.cs"
render Tests.csproj "$tests/$name.Api.Tests.csproj"
render RouteInventoryTests.cs "$tests/Integration/RouteInventoryTests.cs"
cp "$tpl/schemathesis.toml" .
cp "$tpl/ci.yml" .github/workflows/ci.yml
echo 'extends: ["spectral:oas"]' > .spectral.yaml

cat > "$api/$name.Api.csproj" <<XML
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
  </PropertyGroup>
</Project>
XML
cat > Directory.Build.props <<XML
<Project>
  <PropertyGroup>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
  </PropertyGroup>
</Project>
XML
cat > "$api/Properties/launchSettings.json" <<JSON
{ "profiles": { "http": { "commandName": "Project", "applicationUrl": "http://localhost:5080",
  "environmentVariables": { "ASPNETCORE_ENVIRONMENT": "Development" } } } }
JSON
dotnet new gitignore >/dev/null
printf '\n.hypothesis/\n.schemathesis/\n' >> .gitignore
dotnet new sln -n "$name" >/dev/null
dotnet sln add "$api" "$tests" >/dev/null
echo "Created $name in $(pwd)"
