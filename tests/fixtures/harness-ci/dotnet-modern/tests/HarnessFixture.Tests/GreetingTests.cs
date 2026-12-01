using HarnessFixture;
using Microsoft.VisualStudio.TestTools.UnitTesting;

[assembly: Parallelize(Scope = ExecutionScope.MethodLevel)]

namespace HarnessFixture.Tests;

/// <summary>Tests of <see cref="Greeting"/>.</summary>
[TestClass]
public sealed class GreetingTests
{
    /// <summary>A name is trimmed and greeted.</summary>
    [TestMethod]
    public void ForReturnsGreetingWithTrimmedName()
    {
        // Arrange
        const string name = "  Ada ";

        // Act
        var greeting = Greeting.For(name);

        // Assert
        Assert.AreEqual("Hello, Ada.", greeting);
    }

    /// <summary>A blank name is greeted as world.</summary>
    [TestMethod]
    public void ForReturnsWorldGreetingForBlankName()
    {
        // Arrange
        const string name = " ";

        // Act
        var greeting = Greeting.For(name);

        // Assert
        Assert.AreEqual("Hello, world.", greeting);
    }
}
