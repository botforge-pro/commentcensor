# Changelog

## [0.3.7] - 2026-12-17

### Added

- Reports now link to the [manifesto](https://botforge-pro.github.io/commentcensor/).
  The full text still appears in the terminal for offline reading.

### Changed

- commentcensor now accepts `tree-sitter-language-pack>=0.7,<2.3` and detects
  Python docstrings with the newer grammars. If you pinned the dependency
  below 1.27 for commentcensor, you can remove that pin after upgrading.

## 0.3.6 — 2026-12-07

### Fixed

- Install `tree-sitter-language-pack` below 1.27. Its 2.0.0 no longer has `get_parser`, so a
  fresh install stopped at import and every CI that installs commentcensor failed before it read a
  file. From 1.27 a Python docstring no longer reached the scanner, so a docstring passed
  undeclared. 1.25.2 is the newest release the tests pass on.

## 0.3.5 — 2026-10-12

### Fixed

- In a Go `_test.go` file only the doc comment of an example function counts as published
  documentation: pkg.go.dev shows an `Example…` function with its comment, and nothing else from a
  test file. A doc comment over a test, benchmark or helper used to pass undeclared and is now
  reported: say why a test exists in the message it fails with, or declare the comment.

## 0.3.4 — 2026-10-12

### Fixed

- Recognize a Go doc comment on an exported field of an exported struct, an embedded field, a
  method or embedded type of an exported interface, a spec inside a grouped `type ( … )`, a member
  of a struct or interface alias, and a field of a struct nested in an exported field as published
  API documentation. `go doc` and pkg.go.dev publish them with the type, and
  0.3.3 reported each as an undeclared comment.
- A Go comment counts as documentation only when it sits directly over its declaration, as
  `go doc` requires. A comment that ends the line before a declaration, or is parted from it by a
  blank line, was taken as its documentation and passed undeclared; it is now reported. Expect new
  findings where such a comment stood: declare it or remove it.

## 0.3.3 — 2026-09-20

### Fixed

- Recognize DocC documentation on cases of public Swift enums as published API
  documentation.

## 0.3.2 — 2026-09-18

### Fixed

- Recognize Kotlin documentation on classes and properties as published API documentation.

commentcensor treats every comment in your code as an error until you write
down why it cannot be avoided, on the grounds that a comment is a second
source of truth: the code changes, the sentence beside it goes on asserting
what used to be true, and readers believe it.

Changes are documented here in the format of
[Keep a Changelog](https://keepachangelog.com/).

## [0.3.1] - 2026-09-16

### Fixed

- `documentation` now recognises KDoc on public Kotlin declarations and DocC
  comments on explicitly public or open Swift declarations. Version 0.3.0 described
  the setting as language-owned documentation but implemented it only for Go and
  Python, leaving generated Kotlin and Swift references unable to use it.

## [0.3.0] - 2026-09-12

### Added

- `documentation`, the address where a project's reference is published. With
  it set, a comment that the language's own generator publishes needs no entry
  of its own: a docstring of a public name, a Go doc comment on an exported
  declaration. A comment anywhere else is unaffected, and so is a project that
  does not set it.

  ```yaml
  documentation: https://pkg.go.dev/example.com/thing
  ```

  The address is read rather than believed. The page must name something the
  exempted comments document, so one that leads nowhere, or to another
  project's page, fails the run with exit code 2. The page is kept under
  `$XDG_CACHE_HOME` for a week, so the check costs one request and then
  nothing.

### Changed

- The README promised a second setting would be the last. It was not. A
  comment is a second source of truth, and that is exactly what a published
  reference is not: it is built from the comment. Refusing that case was
  refusing the one comment with no better home to move to.

## [0.2.0] - 2026-09-08

### Fixed

- In SQL, `-- name:` passes as a directive only when a single token follows
  it, which is what a query name is. Anything else after it is prose that was
  hiding behind the directive and going unreported: `-- name: get-wiki, the
  one the settings page reads` was read as an instruction to a tool.

  A repository that passed on 0.1.0 may report comments now. Each of them was
  always there; the check was looking past them.

## [0.1.0] - 2026-09-08

First public release. Requires Python 3.11 or newer:

```
python -m pip install git+https://github.com/botforge-pro/commentcensor.git
```

### Added

- `commentcensor <path>` reports every comment in the code under that path
  that is not declared in `.commentcensor.yaml`. It exits 1 both when a
  comment has no declaration and when a declaration names a comment that is
  no longer there, so a deleted comment takes its declaration with it.
- Python, Go, SQL, Swift, Kotlin, TypeScript and JavaScript, parsed with
  tree-sitter, so a `#` inside a string or a `//` inside a URL is not taken
  for a comment. Python docstrings count as comments.
- `.commentcensor.yaml` takes two keys and no more. `skip` lists paths left
  out of the check. `allow` declares a comment that stays: the file it is
  in, its text exactly as printed, and a free-text field naming which
  replacements were attempted first — a name, an extracted function, a log
  line, a test — and what each of them could not carry. A declaration is
  matched by the comment's own text rather than by its line, so moving the
  code keeps the exception and rewording the comment loses it.
- Passed without a declaration: a licence header in the first five lines, a
  shebang, a section marker (`// MARK:`, `# region`), and a directive
  addressed to a tool rather than a reader (`# noqa`, `# type: ignore`,
  `//go:embed`, `// swiftlint:disable`, `@ts-expect-error`).
- The reasoning behind all of it is `MANIFESTO.md`, installed with the
  package and printed after the findings of a failing run.

[0.3.7]: https://github.com/botforge-pro/commentcensor/releases/tag/v0.3.7
[0.3.1]: https://github.com/botforge-pro/commentcensor/releases/tag/v0.3.1
[0.3.0]: https://github.com/botforge-pro/commentcensor/releases/tag/v0.3.0
[0.2.0]: https://github.com/botforge-pro/commentcensor/releases/tag/v0.2.0
[0.1.0]: https://github.com/botforge-pro/commentcensor/releases/tag/v0.1.0
