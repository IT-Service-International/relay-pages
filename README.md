# n0hup // RELAY | Personal Unix Homepage

**Connection lost. Mission continues.**

Personal Unix homepage and project hub for RELAY / n0hup.

[Live website](https://n0hup.codeberg.page/) · [RELAY Engineering](https://n0hup.codeberg.page/services.html)

> Maintained by IT Service International.

## Release discipline

Every published update increments the site version in `system/version.txt` and synchronizes `notes/index.json`. Add a dated entry to `logs/relay.log`; update relevant Notes and sitemap dates. Preserve historical release numbers. Use patch increments for fixes/editorial updates, minor increments for new capabilities, and major increments for incompatible changes.

Publish the existing Codeberg `pages` branch, without force-pushing. Verify the deployed files after pushing. Current release: **2.4.3 - DESKTOP**, 2026-12-09.

## License

All rights reserved. See [LICENSE](LICENSE). Separately licensed materials retain their own terms.

## Standards documentation

Public catalogue: https://n0hup.nl/docs/standards/. Source and release CI: https://github.com/IT-Service-International/relay-standards.

## Website themes

Auto follows the device colour scheme. Light and Dark override it. The choice is saved across the website and documentation on the same origin. See [theme maintenance](docs/THEMES.md) and [release notes](https://n0hup.nl/notes/themes-2.4.0.html).
