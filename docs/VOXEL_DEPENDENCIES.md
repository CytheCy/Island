# Stage 2A toolchain

For [Stage 2B production terrain](PRODUCTION_TERRAIN.md), see the separate production notes. Both stages use the same pinned extension.

Use the original Godot 4.8 stable standard Linux x86-64 editor (6b1d9928d). Close the game and run these commands from the repository root.

```bash
./install-lab.sh
./run.sh
```

The installer needs Bash, curl, unzip and sha256sum. It verifies Zylann's [v1.7x GDExtension archive](https://github.com/Zylann/godot_voxel/releases/tag/v1.7x) against SHA-256 `600737572a5e25541ba6f503e842a3717ba19afafa5474510a6ceff995a1d2d8`. It extracts the Linux x86-64 editor and release libraries, manifest, editor assets and license to ignored `addons/zylann.voxel/`. Reuse the verified .tools/vox.zip offline. No compiler or changes to the engine installation are needed. On an uninstalled checkout the lab shows installation instructions. To uninstall with Godot closed, move only that add-on outside the project and remove its exact line from .godot/extension_list.cfg.

The manifest requires 4.4.1 or newer. [Installation notes](https://voxel-tools.readthedocs.io/en/latest/getting_the_module/) and the release warn of less testing for the extension. On this 4.8 build the first editor scan with a previously undiscovered extension aborted on shutdown twice. The installer registers its single path in the generated extension list **before** import. A fresh isolated export worked with this sequence. Rerun the installer after clearing .godot. The failure mechanism has not been isolated upstream.

The [v1.7 module release](https://github.com/Zylann/godot_voxel/releases/tag/v1.7) instead bundles a modified Godot from the 4.7 branch with Linux editor and separate release template. Module users must match editor, templates and precision or compile both with the module. Do not combine distributions. The standard extension path worked here, so we did not switch engines.

## Source and distribution

Reviewed the [tagged source](https://github.com/Zylann/godot_voxel/tree/v1.7), including generators/graph, edition, terrain and doc/source. In this version the block OutputType node ID is 44 but the GDScript enum omits it. Recheck this and the packed shader attributes on every upgrade. The [MIT license](https://github.com/Zylann/godot_voxel/blob/v1.7/LICENSE.md) permits modification and distribution. Include the copyright and permission notice, Godot notices and relevant third-party notices when shipping. The lab shader implements the documented [Transvoxel mask and material layout](https://voxel-tools.readthedocs.io/en/latest/smooth_terrain/).

Use regular [Godot 4.8 templates](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) with the extension. To repeat the Linux release smoke check, download Godot_v4.8-stable_export_templates.tpz to .tools/templates.tpz and run the following commands.

```bash
echo 'b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78  .tools/templates.tpz' | sha256sum -c -
unzip -o .tools/templates.tpz templates/linux_release.x86_64 -d .tools
tests/export_lab.sh
```

The script exports a temporary copy with all resources (includes dynamically loaded lab scripts), runs its headless integration suite and deletes the copy. Distribute the executable, PCK and libvoxel.linux.template_release.x86_64.so together. The isolated release passed here. Desktop graphics tests used the editor executable. Other architectures require the corresponding binaries and independent QA.
