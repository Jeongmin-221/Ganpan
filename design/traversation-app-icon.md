# Traversation app icon

The user supplied the cafe illustration and requested it as the production app icon on2026-11-03. They then clarified that the exterior white field must not appear.

- Original supplied image: [traversation-app-icon.png](traversation-app-icon.png), retained unchanged.
- Project master: [traversation-app-icon-cutout.png](traversation-app-icon-cutout.png), with transparent exterior corners. The interior speech bubble and illuminated sign remain part of the artwork.
- Editing used the built-in imagegen tool in background-extraction mode, not the CLI/API fallback.
- [generate_app_icons.py](../flutter_app/tool/generate_app_icons.py) creates the existing five Android density slots, adaptive artwork, and fifteen iOS icon files. Android's adaptive background is teal `#0094A8`; opaque legacy/iOS slots composite onto that same color. No exterior white icon background is configured.

Android resources were built into the production project's ARM64 debug APK, and the packed artwork's RGBA pixels were verified against the project master before installation. iOS asset dimensions were generated from the existing `Contents.json`; an iOS build was not performed.

Final built-in edit prompt:

> Use case: background-extraction. Edit target: the attached finished Korean cafe app icon illustration. Remove ONLY the exterior white border/background outside the existing rounded-square illustration, making those outside areas genuinely transparent. Keep the entire cafe illustration, its teal night sky, shop, lights, plants, furniture and composition unchanged. Keep the Korean sign text exactly '한국어' with the same shapes and lettering. Keep the interior cream-white speech bubble and illuminated sign; they are part of the illustration. Tight framing to the artwork with no extra padding, white frame, white edge or halo. Preserve the current 1024x1024 square canvas and current art as faithfully as possible. No new elements and no redesign. The app launcher must display only the artwork, without any exterior white field.
