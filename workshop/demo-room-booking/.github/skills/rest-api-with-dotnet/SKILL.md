---
name: rest-api-with-dotnet
description: Build or extend a REST API in .NET / C# (ASP.NET Core) from an API spec (OpenAPI/Swagger) and requirements, producing code plus unit, integration and contract tests. Use whenever the user wants to implement endpoints, scaffold a Web API project, turn an OpenAPI file or a list of requirements/user stories into C#, add tests to a .NET API, or review a .NET API's structure, REST design or security, even if they don't mention OpenAPI or testing.
---

# REST API with .NET

Turn an API spec and requirements into working, tested ASP.NET Core code. The spec is the contract: change it first, then the code.

## Inputs

| Input | Typical form | If missing |
| --- | --- | --- |
| API spec | `openapi.yaml` / `.json` | Draft one from the requirements and get it approved before coding |
| Requirements | User stories, business rules, acceptance criteria, user flows | Derive rules from the spec, list them as assumptions, ask to confirm |

If both are missing, ask what the API should do. If an existing codebase is given, follow its structure, framework version, test library and error format. The layout here is for new projects; don't restructure someone's repo unasked.

## Workflow

### 1. Read and trace
Read both inputs fully. Build a traceability table: each requirement or rule → operation → status code and error code → test. It exposes rules no endpoint covers and endpoints no requirement asks for.

### 2. Reconcile
Look for conflicts and gaps: spec and requirement disagree, a rule has no error response, unbounded lists, unclear ownership ("who may cancel?"), time zones, concurrency. Ask about the ones that would change behaviour or data. For minor ones choose the safer option and record it. Never silently pick a side between spec and requirement.

### 3. Fix the contract
Complete the spec before code: `operationId`, every response including errors, constraints on every input, `additionalProperties: false` on request bodies, one problem-details schema, security scheme. Lint it. See `references/best-practices.md`.

### 4. Set up the project
For a new project:

```bash
bash <skill-dir>/scripts/scaffold.sh <Name> <path/to/openapi.yaml> <output-dir>
```

Read `references/project-structure.md` for where code belongs and when to split into more projects.

### 5. Implement in thin vertical slices
One operation at a time, in dependency order (create before get before cancel):
1. Write the failing tests for its rules and status codes.
2. Domain model and rule.
3. Request and response types that mirror the spec schemas.
4. Endpoint: bind, call the domain, map the result. No business logic here.
5. Run the tests; move on when green.

Read `references/testing.md` before writing the first test.

### 6. Secure
Walk `references/security.md` (OWASP API Security Top 10, 2023) for every operation. Object-level authorization is the one most often forgotten: any endpoint that takes an id needs a test where a different user tries it. If the user says authentication is out of scope, say what stays exposed.

### 7. Verify
```bash
bash <skill-dir>/scripts/verify.sh <project-dir> [bearer-token]
```
It lints the spec, builds with warnings as errors, runs the tests, and fuzzes the running API against the spec. Fix failures at the cause. If a test and the code disagree, check the requirement before changing either; never weaken a test or a check just to get green.

### 8. Report
Tell the user, in this order:
- What was built (operations) and where
- Result of each check: passed, failed, or **not run** and why
- Assumptions and open questions
- What is not production-ready (for example in-memory storage, development tokens)

A check that could not run (no SDK, no package feed, tool missing) is "not run", never "passed".

## Defaults for new projects

| Choice | Default | Change when |
| --- | --- | --- |
| Runtime | .NET 10 (LTS) | The repo or user targets another version |
| Style | Minimal APIs, grouped per resource | The team uses controllers |
| Errors | `application/problem+json` with a stable `code` | An existing error format |
| Validation | Built-in `AddValidation()` | The repo uses FluentValidation |
| Tests | xUnit + `WebApplicationFactory` + Schemathesis | The repo has its own stack |
| Storage | Interface plus in-memory | Requirements name a database: use EF Core and test against the real engine |

Check current package versions and APIs in official documentation when unsure; don't guess package names.
