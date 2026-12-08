# Security policy

## Reporting a vulnerability

Please do not open a public issue for a vulnerability.

Use GitHub's private vulnerability reporting for the repository:

1. Open the repository's **Security** tab.
2. Choose **Report a vulnerability**.
3. Include reproduction steps, affected versions, impact, and any suggested mitigation.

If private reporting is unavailable, contact the maintainer through the GitHub profile associated with `FoldingSpaceIntelligence/pointat` and ask for a private channel.

## Sensitive information

Never include the following in an issue, pull request, screenshot, or public build:

- Production signaling domains.
- TURN usernames or credentials.
- Cloudflare, Dokploy, or server access tokens.
- Android signing keys.
- APK artifacts containing a private default server.
- Personal screen content, phone numbers, or six-digit pairing codes from a live session.

## Security model

- Pairing codes are six digits, single-use, and expire after ten minutes.
- Join attempts are rate-limited.
- The signaling service forwards SDP/ICE and does not process media.
- Media uses WebRTC DTLS-SRTP encryption.
- TURN relays encrypted packets but can observe connection metadata.
- The app does not request Android accessibility-service control.
- The overlay is non-touchable; it points but cannot operate another app.

These properties reduce risk but do not replace reviewing your own self-hosted deployment, TLS configuration, firewall rules, and TURN password.
