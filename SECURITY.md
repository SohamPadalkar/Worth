# Security Policy

## Supported Versions

Worth is currently in alpha development.

| Version | Status |
|---|---|
| 0.1.x | Active development |
| Earlier versions | Unsupported |

Security fixes will generally be incorporated into the latest development version.

## Reporting a Vulnerability

Please do not publicly disclose vulnerabilities that could expose financial records, signing credentials or sensitive user information.

Report security vulnerabilities privately through GitHub's private vulnerability reporting feature, when enabled.

If private reporting is unavailable, contact the maintainer privately.

Include:

- A description of the vulnerability.
- The affected application version.
- Steps to reproduce the issue.
- Potential security impact.
- Suggested remediation, if available.

Please use fictional financial records when demonstrating vulnerabilities.

## Security Principles

Worth aims to follow these principles:

- Local-first financial data processing.
- Minimal collection of user information.
- No hardcoded credentials.
- Secure handling of release signing keys.
- Explicit confirmation before destructive operations.
- Validation of financial inputs.
- Transactional database operations where appropriate.

## Known Limitations

The current alpha does not provide dedicated database encryption, biometric authentication or encrypted financial exports.

Backup files should be treated as sensitive personal information.

## Responsible Disclosure

Please allow the maintainer reasonable time to investigate and address reported vulnerabilities before public disclosure.

Thank you for helping make Worth safer.