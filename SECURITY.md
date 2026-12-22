# Security Policy

## Supported Version

| Edition | Platform | Status |
| --- | --- | --- |
| WordSky Community Edition `1.0.0` | Android (`minSdk 26`) | Community Example |

## Reporting a Vulnerability

Please report security or privacy concerns privately using **GitHub Security Advisories** once Private Vulnerability Reporting is enabled on this repository:
`https://github.com/ommaurya638/wordsky-community-edition/security/advisories/new`

Do **not** open public issues for exploitable vulnerabilities, and never share credentials, tokens, or personal information.

## Security Posture
- Completely offline: zero `INTERNET`, `ACCESS_NETWORK_STATE`, or `AD_ID` Android permissions.
- Zero ads, analytics, Firebase SDKs, or backend integrations.
- Android `allowBackup="false"`, `usesCleartextTraffic="false"`, and `flutter_deeplinking_enabled="false"`.
- Debug signing only by default.
