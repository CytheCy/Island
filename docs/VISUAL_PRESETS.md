# Local visual presets

Open **F8** on an island. Choose a treatment from 1–5, adjust the sliders, enter a name and press **Save**. The dropdown loads a saved copy. Save with the selected name to update it, or enter a new name to save a variation. Duplicate and Rename use the selected stored preset and the text field as the destination. A name already in use by another entry is rejected. **Reset style** loads the built-in defaults. **Original Stage 3D** restores the reference materials and lighting.

**Export JSON** writes the current named values. **Import JSON** previews a validated document. Save under an unused name to add it to the library. Local files live in Godot's user data directory, typically `~/.local/share/godot/app_userdata/Island/`. The separate `art-style.txt` remembers the last explicitly chosen comparison for `./art.sh`. The ordinary Island style preference lives in `settings.cfg`. The lab does not automatically apply a custom preset at launch.

Format 1 has exactly four fields. The `name` is a trimmed valid filename of 1–32 characters. The numeric `style` is an integer 1–5. The `format` is 1. The `values` object has exactly the controls from [Styles.limits(style)](../art/styles.gd), with finite numbers on the specified ranges and steps. The limit is 4096 bytes per import. The local `art-presets.json` array holds up to 80 entries. Writes use a sibling temporary file and rename. Imports use the JSON parser and scalar validation. They cannot load scripts, resources, shader code or file references.

Common controls default to 1 except for the 0.125 m detail scale and quality 2. Quality 0 keeps broad color and material shading. Quality 1 adds surface patches and simplified chips. Quality 2 includes the finest marks. Scale adjusts visible breakup only. Set variation and detail to zero individually to inspect the contribution of each. The comparison mode, camera, resolution, seed and lighting direction are outside preset data.


Format 1 retains the original 18 controls for styles 1–4. Style 5 adds 18 Salish controls with the same strict scalar validation. Its visibility starts at 0.8, bearing at 90°, span at 96° and height at 2.7°. Other additional controls start at 1. Unknown and missing keys fail validation. Import older presets directly. Stage 4A readers cannot use style 5. Island recipes, save versions and material identifiers are independent of this format.

## Stage 4B

The full format-1 Salish schema adds Moisture influence, Roughness, Transition width and Surface relief. The exact former 36-key schema loads with defaults for these four controls. Partial sets fail validation. See [material quality](MATERIAL_QUALITY.md).
