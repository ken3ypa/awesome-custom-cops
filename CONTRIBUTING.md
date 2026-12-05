# Contributing to Awesome Custom Cops

Thanks for considering a contribution! This catalog focuses on **reusable custom cop ideas and patterns** rather than exhaustive lists of generic RuboCop gems.

## What makes a good entry?

- **Solves a concrete, recurring problem** (migration safety, performance footguns, security hazards, upgrade guards, architecture boundaries, or flaky tests).
- **Transferable**: Useful as inspiration beyond a single company's internal naming.
- **Self-contained explanation**: Readers should understand what the cop prevents without having to open the external link first.

## Entry format

```markdown
### Short imperative title
- **Why**: 1–2 sentences explaining the problem prevented and preferred alternative.
- **Pattern**:
  ```ruby
  # bad
  ...

  # good
  ...
  ```
- **Reference**: Source name [`Department/CopName`](<commit-pinned-permalink>)
```

## Link durability rules

To prevent link rot:

1. **Pin file links to a commit SHA or release tag** (for example, `https://github.com/<org>/<repo>/blob/<full-sha>/...` instead of `blob/main/...`), especially when linking into large application repositories where transitional cops may later be removed or moved.
2. **Use repository root URLs** for the *Real-World Cop Repositories* section.
3. **Tag non-English articles** with a language marker such as `[JP]`.
4. Verify that every added URL returns HTTP 200 before opening a pull request.
