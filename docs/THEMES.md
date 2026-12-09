# Website themes

Release: 2.4.5, 2026-12-09.

The website supports Auto, Light and Dark. Auto is the default and follows the device colour scheme. A manual choice overrides the device setting. The browser stores the mode under `relay.theme.v1` in localStorage. Preferences apply to one origin, not across domains or devices.

`assets/theme.js` runs in the document head before styles. It applies the initial mode, updates the browser theme colour, follows device changes in Auto mode, and synchronizes open tabs. It adds a localized control next to the language selector. Documentation pages use their existing language links. Tools and BBS use the navigation bar.

If storage is unavailable, switching still works on the current page. Without matchMedia, Auto uses dark. Without JavaScript, the original dark styles remain active.

## Colour system

`assets/theme.css` defines light values for shared colour tokens. Existing CSS uses those tokens with the original dark values as fallbacks. Product palette swatches, images, PDFs and downloadable files retain their original colours.

The light palette uses white (#FFFFFF), graphite (#202124), steel blue (#34495E), RELAY green (#526B57) and neutral borders (#D1D5DB). Functional warning and error text uses dark amber (#825500) and red (#A32920).

## Updating the documentation portal

The standards portal is generated in the separate relay-standards project. This site release changes its published HTML and CSS, not that project's generator. A fresh portal export can overwrite the theme integration.

Before publishing a new export:

1. Preserve the head import of assets/theme.js before styles and the final assets/theme.css import. Use paths relative to each page.
2. Preserve theme tokens in docs/standards/style.css. Keep original dark values as fallbacks.
3. Keep the `.lang` links and `data-language-choice` attributes so the theme control stays next to language selection.
4. Run `python3 tools/check_site_release.py` and check the catalogue, an article, search, all seven languages and mobile RTL in both themes.

Do not publish an export that removes the shared theme assets. Integrate these requirements into the upstream generator before its next portal release.

## Release checks

Run `python3 tools/check_site_release.py` before every site release. It checks version agreement, the release log, the Notes index, release-note files, translations, sitemap and theme imports on all public HTML pages.

After pushing, compare the live version, log, Notes index, release note and theme assets with the committed files. Confirm the Codeberg pages branch and the GitHub and GitVerse main mirrors have the same commit. Do not overwrite mirror-only changes or force-push.

## Homepage emblem

The homepage shows assets/avatar-light-2.4.2.png in Light mode and assets/avatar-dark-2.4.4.png in Dark mode. Auto follows the resolved theme. CSS controls visibility, so no separate logo preference is stored. Both images keep their terminal prompts. The approved light image is unchanged. The dark image includes two thin neon rings, illuminated clouds and a softly lit left edge of the moon. Its background size is 120%, with a soft edge mask to blend the image background into the page while retaining both rings and the halo. The former assets/avatar.webp remains available for rollback.

## Approved brand collection

The /brand/v1.0/ catalog contains six original emblems and twelve static or animated RELAY_ compositions. Brand Book and [RSC-004](https://n0hup.nl/docs/standards/articles/standards--RSC-004-typography-colors.html) revision 1.2 document theme selection, print use, supplementary illustrations and reduced-motion behavior. The standalone gallery does not use the website navigation or theme selector.
