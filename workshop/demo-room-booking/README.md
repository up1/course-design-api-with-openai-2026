# Process to Book a Room
* Create OpenAPI specification for the room booking API
* Save the specification as `api/openapi.yaml`
* Lint the specification using Spectral CLI
* Generate mock server using Prism CLI
* Test the mock server with curl commands


## Design OpenAPI spec
- File `./api/openapi.yaml`

## Validate and Lint OpenAPI spec
* https://www.npmjs.com/package/@stoplight/spectral-cli

```
$echo 'extends: ["spectral:oas"]' > .spectral.yaml
$npx @stoplight/spectral-cli lint api/openapi.yaml -r .spectral.yaml
```

## Generate Mock server
* https://www.npmjs.com/package/@stoplight/prism-cli

```
$npx @stoplight/prism-cli mock api/openapi.yaml -p 4010

# without security
$curl http://127.0.0.1:4010/api/v1/rooms

# with security
$curl --location 'http://127.0.0.1:4010/api/v1/admin/bookings?page=2439&pageSize=95' \
--header 'Authorization: Bearer dfdfdf'
```

## Implement code with .NET C# follow from OpenAPI spec

Initial project
```
$dotnet new sln -n RoomBooking
$dotnet new web   -o src/RoomBooking.Api

$dotnet new xunit -o tests/RoomBooking.Tests
$dotnet sln add src/RoomBooking.Api tests/RoomBooking.Tests
$dotnet add tests/RoomBooking.Tests reference src/RoomBooking.Api
$dotnet add tests/RoomBooking.Tests package Microsoft.AspNetCore.Mvc.Testing
$rm tests/RoomBooking.Tests/UnitTest1.cs

$dotnet build
$dotnet run --project src/RoomBooking.Api
```