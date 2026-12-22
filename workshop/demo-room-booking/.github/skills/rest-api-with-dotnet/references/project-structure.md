# Project structure

```
<Name>/
├── <Name>.slnx
├── Directory.Build.props        # nullable, warnings as errors for all projects
├── api/openapi.yaml             # the contract, source of truth
├── src/<Name>.Api/
│   ├── Program.cs               # wiring only: services, middleware, route groups
│   ├── Contracts/               # request/response records and JSON converters
│   ├── Domain/                  # entities, rules, store interfaces; no ASP.NET types
│   ├── Endpoints/               # one file per resource, plus Problems.cs (error → HTTP)
│   ├── Infrastructure/          # database, external clients (add when needed)
│   └── Security/                # authentication, policies, limits, headers
├── tests/<Name>.Api.Tests/
│   ├── Unit/                    # domain rules, no HTTP
│   ├── Integration/             # through HTTP with WebApplicationFactory
│   └── Security/                # attack tests
├── .spectral.yaml
├── schemathesis.toml
└── .github/workflows/ci.yml
```

## Dependency direction
`Endpoints → Domain ← Infrastructure`. Domain knows nothing about HTTP or the database, so its rules can be tested in milliseconds.

## Growing
- Up to a handful of resources: one API project with folders.
- Many resources: group by feature (`Features/Bookings/{Endpoints,Contracts,Rules}`).
- Domain shared by several hosts, or boundaries need enforcing: split into `.Domain`, `.Infrastructure`, `.Api` projects.

Don't add layers, mediators or generic repositories before something needs them.
