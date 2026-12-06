# Git commits

- Never add a `Co-Authored-By` trailer, or any other Claude attribution, to commit messages.
- Write commit messages following the Angular Conventional Commits convention:

  ```
  <type>(<scope>): <summary>

  <body>

  <footer>
  ```

  - `type`: one of `build`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `test`.
  - `scope`: optional, the module or area affected.
  - `summary`: imperative present tense, no initial capital, no final period.
  - `body`: optional, explains why the change was made.
  - `footer`: optional, for `BREAKING CHANGE:`, `DEPRECATED:` and issue references.
