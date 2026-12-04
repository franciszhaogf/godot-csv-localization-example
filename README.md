# Godot CSV localization example

For developers adding English–Simplified Chinese UI to a small single-player PC game. This free repository provides a CSV viewer and integration example; the separately licensed kit provides an optional editable starting catalog.

## Try first, then choose the catalog

[Download the offline browser preview](https://github.com/franciszhaogf/godot-csv-localization-example/releases/download/browser-preview-v1/browser-preview.html) and open the HTML file. Switch languages and named values with **three synthetic examples**, without installing Godot. These are not the kit’s 24 free entries or its 96-entry catalog.

For the actual wording, context notes and Godot demo, [download the 24-entry free sample](https://franciszgf.itch.io/simplified-chinese-ui-godot4#demo) before buying.

| What you get | Free sample | Full pack — US$5 |
| --- | --- | --- |
| English–Simplified Chinese entries | 24 | 96 total: the same 24 plus 72 more |
| Coverage across six UI areas | 4 entries per area | 16 entries per area |
| Editable catalogs | CSV and JSON | CSV and JSON, plus the 96-entry XLSX workbook |
| Godot demo, guide and catalog checker | Included | Included |
| Commercial games and client projects | Allowed under the asset license | Allowed under the same asset license |

The **72 additional entries** expand menus/pause, audio/video, input/accessibility, save/load, confirmations/errors, and gameplay/results by 12 entries each. They include music-volume and key-binding labels, save-overwrite confirmations, storage-space errors, checkpoint notifications and elapsed-time results. These are text entries, not implementations of those features.

**[Get the 96-entry full pack for US$5 on itch.io](https://franciszgf.itch.io/simplified-chinese-ui-godot4)** if that extra coverage and editable workbook fit your project. The free sample is included in the 96, not added on top.

Both editions are AI-assisted; no independent human translator or native-speaker review is claimed. The kit demo was checked in Godot 4.6 on macOS; other versions/platforms and your integration are unverified. It demonstrates text switching and formatting, not saving, audio control or gameplay. Custom translation and complete game localization are outside its scope.

The repository’s MIT license covers its new code and documentation, not the separately licensed catalogs or fonts. The Godot source project starts without those assets; supply the free sample or your own licensed CSV as described below. No purchase is needed to use either repository viewer.

## Requirements and current verification

- Target: Godot 4.6, using GDScript and the compatibility renderer.
- A licensed UTF-8 CSV with the required `keys`, `en`, and `zh_CN` columns.
- An installed system font with Simplified Chinese glyphs. The example requests
  common system font families; no font is embedded or installed for you.

On 2026-11-29, this new project passed a clean headless import and 102 behavior
checks using Godot `4.6.stable.official.89cea1439` on macOS. These included
48 lookups against the genuine 24-entry sample, three named-value locale
switches, input-error handling, and reload recovery. The sample, fixtures,
and checking script were kept in a separate temporary project copy; none are
distributed here. This is this example's own runtime check, not reused QA
from the separate product.

Headless checks do not establish visible Chinese glyph rendering, window
layout, exported builds, other Godot versions, or other operating systems.

## Supply the existing free sample locally

1. Visit the [existing kit page and its 24-entry free sample](https://franciszgf.itch.io/simplified-chinese-ui-godot4).
   Download the free sample ZIP and extract it outside this project. A purchase
   of the full pack is not required for this example.
2. Read the sample's own license. Copy only its `demo/data/ui.csv` into this
   project's local input directory:

   ```sh
   mkdir -p local_data
   touch local_data/.gdignore
   cp "/path/to/extracted-sample/demo/data/ui.csv" local_data/ui.csv
   ```

   Replace the source path with your actual extraction path. The entire
   `local_data/` directory is ignored by Git. Its `.gdignore` also prevents
   Godot from automatically importing that directory; this example reads the
   raw file directly.
3. Open `project.godot` in Godot 4.6, allow the editor to scan the source, and
   run the project. Alternatively, with your existing engine on `PATH`:

   ```sh
   godot --path . --editor
   ```

No network request or download is performed by this project. Do not commit
the sample, its other catalogs, workbook, archives, fonts, guides, or previews.
The source project intentionally starts without those assets.

## Use the viewer

1. With no CSV present, the window explains the missing input. Translation
   controls remain disabled; it does not manufacture sample data.
2. With valid data, the status reports the number of loaded keys. Choose any
   key in the selector. The **Translated template** field shows the file's
   actual text for the current locale.
3. Select **English** or **简体中文**. The viewer calls
   `TranslationServer.set_locale()` and refreshes the selected key using
   `tr(key)`. Keep braces and token names unchanged in your data.
4. For a template containing `{slot}`, leave the JSON values as `{"slot": "2"}`.
   The **Formatted result** applies `translated.format(values)` after the
   lookup. Choose a matching key from your file and compare both languages;
   the supplied number should remain the same.
   Supply preformatted strings when the display format matters: Godot's JSON
   parser represents JSON numbers as floating point, so a numeric `2` may
   display differently from the string `"2"`.
5. Use `{}` for a template without named values, or supply the appropriate
   object for a different template. Invalid JSON or a non-object value produces
   a visible message and clears the formatted result. Unprovided placeholders
   remain in the displayed text; this viewer is not a placeholder validator.
6. After changing your local CSV, use **Reload CSV**. A successful reload
   registers a fresh pair of `Translation` resources. A failed reload clears
   previous results and explains the input problem.

Dynamic values such as an action name must already be localized. JSON values
are interpreted as data, not executed as code. This viewer implements no save
system, input rebinding, audio control, or gameplay.

## CSV contract and integration

The existing sample's verified header is:

```text
keys,en,zh_CN,_context,_note
```

The loader requires each of `keys`, `en`, and `zh_CN` exactly once. Additional
columns, including underscore-prefixed comments, are ignored. Those comments
are not Godot translation contexts. Keys must be unique and nonempty; both
translations must be nonempty. Each nonblank record must have the same column
count as the header. Use UTF-8; saving without a byte-order mark is recommended.
The loader does not independently validate the encoding. Quoted CSV
fields are read with `FileAccess.get_csv_line()`.

`csv_translations.gd` creates two `Translation` resources in memory from the
input. `main.gd` registers them with `TranslationServer.add_translation()` and
removes the previous resources before reloading. It deliberately avoids
Godot's CSV import resources so that user-obtained data stays outside the
source payload. To adapt the example, change `CSV_PATH` and the supported
locale columns together; it currently supports only `en` and `zh_CN`.

The application reads `res://local_data/ui.csv` in the editor project. Export
packaging is outside this example: an ignored input directory is not an
asset-delivery solution for a shipped game. In a real game, select an
appropriate licensed-data path and packaging method, then test the export.

## Runtime checks and remaining visual review

The completed headless check exercised the following on this new project:

- Missing input shows setup instructions and disabled translation controls.
- The genuine sample loads its 24 keys, and selecting keys displays its actual
  English and Chinese text.
- Repeated locale switches refresh the selected template and formatted value.
- Invalid JSON and a non-object JSON value show a clear error; valid input
  recovers immediately.
- A duplicate key, missing required column, mismatched record width, or empty
  catalog is rejected with a visible message.
- Reloading valid data does not leave old translations registered.

The engine also accepted a UTF-8 BOM in a separate input check. The example
still recommends a BOM-free UTF-8 file for a straightforward CSV workflow.

When you run or adapt the viewer, inspect its actual window to confirm
Chinese glyphs and the layout are usable on your system. Visible rendering,
exported-build behavior, and cross-platform compatibility remain unverified.

The loader checks structure, not translation quality, placeholder parity,
context suitability, full locale coverage, or your game's integration.

## Rights and publication scope

`LICENSE` applies MIT terms only to this example's newly authored code and
documentation. It does not grant rights to caller-supplied translation data,
the separate asset packs, or other third-party material.

The existing sample and full pack retain their own asset license. This
example does not relicense or redistribute them. Any caller-supplied font or
other third-party material retains its own license too.

The code and this documentation were prepared with AI assistance. No
independent human translation review is claimed. Runtime checks are limited
to the documented headless run; visual review remains pending. No customer
usage, traffic, or commercial outcome is claimed.

The same kit page also offers a US$5 full pack with 96 total entries, including
the 24 free entries. It is an optional related resource; this example only
needs the free sample or another appropriately licensed CSV with the required
columns.
