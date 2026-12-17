// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class BulgariaEdinenGrazhdanskiNomerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "7523169263";
        if (BulgariaEdinenGrazhdanskiNomer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(BulgariaEdinenGrazhdanskiNomer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(BulgariaEdinenGrazhdanskiNomerError error) => error switch
        {
                BulgariaEdinenGrazhdanskiNomerError.Characters => "This number contains characters that are not allowed.",
                BulgariaEdinenGrazhdanskiNomerError.Length => "This number has the wrong number of characters.",
                BulgariaEdinenGrazhdanskiNomerError.Checksum => "This number looks mistyped: its check digit does not match.",
                BulgariaEdinenGrazhdanskiNomerError.Date => "The date of birth in this number is not a real date.",
                BulgariaEdinenGrazhdanskiNomerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = BulgariaEdinenGrazhdanskiNomer.Validate("\u00a7523169263");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(BulgariaEdinenGrazhdanskiNomer id) => $"stored {id.Value.Length} characters";

        var id = BulgariaEdinenGrazhdanskiNomer.Parse("7523169263");
        Assert.Equal("7523169263", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("7523169263", BulgariaEdinenGrazhdanskiNomer.Compact("7523169263"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["7523169263", "\u00a7523169263", ""];
        var accepted = inputs.Where(BulgariaEdinenGrazhdanskiNomer.IsValid).ToArray();
        Assert.Equal(new[] { "7523169263" }, accepted);

        var problems = inputs.Select(BulgariaEdinenGrazhdanskiNomer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<BulgariaEdinenGrazhdanskiNomerException>(() => BulgariaEdinenGrazhdanskiNomer.Parse("\u00a7523169263"));
        Assert.Equal(BulgariaEdinenGrazhdanskiNomerError.Characters, thrown.Error);
        Assert.False(BulgariaEdinenGrazhdanskiNomer.TryParse("\u00a7523169263", out _));
    }
}
