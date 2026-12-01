namespace HarnessFixture;

/// <summary>Builds the greeting that the legacy harness self-test fixture exercises.</summary>
public static class Greeting
{
    /// <summary>Returns a greeting for a name.</summary>
    /// <param name="name">The name to greet; blank names are greeted as "world".</param>
    /// <returns>The greeting text.</returns>
    public static string For(string? name)
    {
        if (name is null || name.Trim().Length == 0)
        {
            return "Hello, world.";
        }

        return "Hello, " + name.Trim() + ".";
    }
}
