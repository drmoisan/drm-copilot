# Task Check: P9-T2

Timestamp: 2026-11-29T17-45
Command: sh SCRATCH/issue-1244-dotnet-build.sh dotnet-legacy (in the fixture root: dotnet new sln and dotnet sln add once, dotnet restore, dotnet format --verify-no-changes --no-restore, dotnet build --no-restore --configuration Release)
EXIT_CODE: 0
Output Summary:
- Created under `tests/fixtures/harness-ci/dotnet-legacy/` the six-file shape of the modern fixture targeting `net48` with `Microsoft.NETFramework.ReferenceAssemblies` 1.0.3: `HarnessFixture.sln`, `Directory.Build.props`, `src/HarnessFixture/HarnessFixture.csproj`, `src/HarnessFixture/Greeting.cs` (null-safe without the `NotNullWhen` annotation that net48 lacks), `tests/HarnessFixture.Tests/HarnessFixture.Tests.csproj` (pinned `Microsoft.NET.Test.Sdk` 17.14.1 and MSTest 3.10.4), and `tests/HarnessFixture.Tests/GreetingTests.cs`.
- Local restore exit 0, format check exit 0, build 0 warnings and 0 errors; the test assembly is `tests/HarnessFixture.Tests/bin/Release/net48/HarnessFixture.Tests.dll`, whose name ends in `Tests.dll` and whose path matches the harness filter `[\\/]bin[\\/]Release[\\/]`.
- Acceptance is CI-observed (`harness-self-test / dotnet-legacy`, pending-CI); no local test run is made, because the test-execution hook denies a direct `dotnet test` and the msbuild and vstest route of the legacy harness is the CI job.
- Build output is ignored by `.gitignore` lines G03 to G05; only the six source files are untracked.
