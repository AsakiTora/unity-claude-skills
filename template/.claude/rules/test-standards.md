---
paths:
  - "Assets/**/*Test*.cs"
  - "Assets/**/Tests/**"
  - "Tests/**/*.cs"
---

# Test Standards

- Test naming: `[Method]_[Scenario]_[ExpectedResult]` (e.g. `TakeDamage_WithFullHealth_ReducesHealthByAmount`), in a `[System]Tests` class
- Every test must have a clear arrange/act/assert structure
- Unit tests must not depend on external state (filesystem, network, database)
- Integration tests must clean up after themselves
- Performance tests must specify acceptable thresholds and fail if exceeded
- Test data must be defined in the test or in dedicated fixtures, never shared mutable state
- Mock external dependencies — tests should be fast and deterministic
- Every bug fix must have a regression test that would have caught the original bug

## Examples

**Correct** (proper naming + Arrange/Act/Assert, NUnit / Unity Test Framework):

```csharp
[Test]
public void TakeDamage_WithFullHealth_ReducesHealthByAmount()
{
    // Arrange
    var health = new HealthModel(maxHealth: 100);

    // Act
    health.TakeDamage(25);

    // Assert
    Assert.AreEqual(75, health.Current);
}
```

**Incorrect**:

```csharp
[Test]
public void Test1() // VIOLATION: no descriptive name
{
    var h = new HealthModel(100);
    h.TakeDamage(25);              // VIOLATION: no arrange step, no clear assert
    Assert.IsTrue(h.Current < 100); // VIOLATION: imprecise assertion
}
```
