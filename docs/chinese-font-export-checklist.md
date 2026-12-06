# Chinese text works in Godot's editor, but not in an exported game

Use this checklist to separate missing translations, missing glyphs and layout
problems. Work in a copy of your project and change one setting at a time.
Supply your own legally usable production CSV and fonts. The three bundled
synthetic rows are test data, not the product catalog; no font is bundled.
The steps reference Godot 4.6 documentation. They are diagnostic guidance, not a
tested export recipe or a guarantee for every CJK language.

## 1. Identify what is failing

Use one known Chinese string from your own data. Compare the same screen and
locale in the editor-run game and the exported build.

- **A key or English text appears:** investigate the loaded catalog, locale and
  translation lookup before changing fonts.
- **Boxes appear where Chinese characters belong:** investigate glyph coverage
  and the font actually used by that control.
- **Readable text is clipped or controls grow:** investigate layout and font
  metrics; loading more translations will not establish the cause.
- **The viewer reports a missing CSV:** investigate the runtime path and export
  contents first.

Record the engine version, renderer, target OS/browser and first failing screen.
An editor screenshot alone cannot establish exported-build behavior.

## 2. Check the font actually assigned

A font installed on your development machine may hide a missing project asset.
[`FontFile.allow_system_fallback`](https://docs.godotengine.org/en/4.6/classes/class_fontfile.html#class-fontfile-property-allow-system-fallback)
allows automatic system fallback. Available system fonts can differ between
machines and platforms.

In a test scene, assign a licensed font file that covers your actual Chinese
characters. Check **Theme Overrides > Fonts** on the failing control before
assuming it inherits the intended font. A shared
[`Theme`](https://docs.godotengine.org/en/4.6/classes/class_theme.html)
can apply through a branch of controls; inspect local overrides as well.

If keeping a Latin display font, configure an explicit Chinese fallback using
the font's **Advanced Import Settings > Fallbacks**, then reimport. Godot's
[`Font.fallbacks`](https://docs.godotengine.org/en/4.6/classes/class_font.html#class-font-property-fallbacks)
is the list used when the current font lacks a glyph. See the official
[font setup guide](https://docs.godotengine.org/en/4.6/tutorials/ui/gui_using_fonts.html#font-fallbacks).
As an isolation check in your copy, disable system fallback on the participating
FontFile resources and compare again. Preserve the original settings for reversal.
This does not establish coverage for characters absent from your test string.

## 3. Separate catalog import from raw-file packaging

Godot's
[CSV translation importer](https://docs.godotengine.org/en/4.6/classes/class_resourceimportercsvtranslation.html)
creates Translation resources. This repository instead opens raw CSV with
`FileAccess`, then registers translations in memory. These are different paths;
do not assume an imported translation proves the raw file is available.

For this viewer, confirm `keys`, `en` and `zh_CN` are present and both translations
are nonempty. `_context` and `_note` are explanatory metadata, not Godot
translation contexts; underscore-prefixed columns are ignored by its standard
CSV importer too.

The local `local_data/` setup is for this source example, not a shipping contract.
In a separate deployment project, choose a licensed-data location, update the
loader path and inspect the export preset's selected resources, exclusions and
non-resource inclusion filter. Godot documents explicit inclusion of raw CSV
in [export resource options](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_projects.html#resource-options).
Use narrow paths rather than exporting unrelated files. Keep this repository's
asset exclusions intact.

## 4. Test the actual result

Export and launch the target build using the required platform setup. Check the
same Chinese string, the longest labels, language switching and named values.
For clipping, inspect the affected control's minimum size, wrapping and container
constraints at your supported resolutions. Change one factor, rebuild and compare;
matching font-size numbers do not prove matching font metrics.

**Current boundary:** this repository's documented headless checks do not verify
visible Chinese glyphs, exported Windows/macOS/Linux/web/mobile builds or your
layout. This checklist adds no such verification. Prepared with AI assistance;
no independent human translation review is claimed.

If you need optional starting wording, the separately licensed
[Chinese UI catalog and 24-entry free sample](https://franciszgf.itch.io/simplified-chinese-ui-godot4)
may help inspect text and structure. A catalog purchase does not fix font coverage,
packaging or layout.
