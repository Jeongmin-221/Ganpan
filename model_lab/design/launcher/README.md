# Model Lab launcher icon

Original artwork: teal field, one ivory speech bubble and two opposing dark
teal arrows. No Flutter mark, existing brand logo, font or external artwork.
The symbol is specific to Model Lab; production Traversation and other apps
are unchanged.

- Editable source: `model-lab-icon.svg` (also `adaptive-foreground.svg`).
- Master raster: `model-lab-icon-1024.png`, 1024×1024, full-bleed opaque teal.
- Android: foreground/background layers at 108dp; critical silhouette within
  the central 66dp safe circle. API 26 adaptive and API 33 monochrome layers.
- Legacy/round PNGs: 48/72/96/144/192px in the five mipmap density folders.
- `launcher-preview.png`: color, round-mask, themed and 48/32/24px inspection.
  Themed preview illustrates the tint/cutout concept; launcher tint is dynamic.
- Regenerate: `python model_lab/tool/generate_launcher_icon.py` (Pillow).
  This changes only the Model Lab design and Android resources.

Android reference: [Adaptive icons](https://developer.android.com/develop/ui/compose/system/icon_design_adaptive).
The 1024 original is not bundled as a Flutter asset. Android compiled resources
are referenced by `android:icon` and `android:roundIcon` in the Lab manifest.
