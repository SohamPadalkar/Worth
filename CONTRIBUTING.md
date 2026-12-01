# Contributing to Worth

Thank you for your interest in improving Worth.

Worth aims to make personal finance management thoughtful, accessible and privacy-conscious.

## Ways to Contribute

- Report bugs.
- Suggest features.
- Improve documentation.
- Improve accessibility and user experience.
- Add automated tests.
- Improve performance and financial accuracy.
- Submit code improvements.

## Development Setup

1. Fork the repository.
2. Clone your fork.
3. Install the Flutter and Android SDKs.
4. Run `flutter pub get`.
5. Run `dart run build_runner build` if database generation is required.
6. Run `flutter run`.

## Branch Naming

Use descriptive branch names:

- `feat/feature-name`
- `fix/issue-description`
- `docs/documentation-update`
- `test/test-description`
- `refactor/component-name`

## Development Principles

### Financial Accuracy

- Store monetary amounts as integer paise.
- Avoid floating-point storage of currency values.
- Keep transfers separate from income and expenses.
- Preserve existing financial records during database migrations.
- Add tests for financial calculations and edge cases.

### Privacy

- Prefer local-first implementations.
- Do not introduce mandatory cloud dependencies without discussion.
- Never commit personal financial records.
- Never commit API keys, passwords or signing credentials.

### Architecture

- Follow the existing feature-oriented project structure.
- Separate presentation, state management and financial logic.
- Use repositories for database access.
- Keep financial calculations independently testable.

### Design

Maintain Worth's existing visual identity:

- Minimal and intentional interfaces.
- Consistent spacing and typography.
- Accessible contrast.
- Support for light and dark themes.
- Clear and predictable interactions.

## Before Submitting a Pull Request

Run:

```bash
dart format lib test
flutter analyze
flutter test
```

Ensure existing tests pass and add tests for new financial behavior.

## Commit Messages

Conventional commit messages are encouraged.

Examples:

- `feat: add recurring transactions`
- `fix: correct monthly budget calculation`
- `docs: improve installation instructions`
- `test: cover savings contribution validation`
- `refactor: simplify transaction repository`

## Pull Requests

Include:

- A clear description of the changes.
- The motivation behind the changes.
- Related issue references.
- Testing performed.
- Screenshots for visual changes.

Use fictional financial data in screenshots.

## License

By contributing, you agree that your contributions will be distributed under the project's MIT License.

---

Make every contribution count.