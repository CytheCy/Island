# Locks and rerolls

* **Random island** resets all locks, sliders and overrides and draws a new world key.
* **New geology** changes the geology key and returns its unlocked settings to Auto. Coast, water and character keys stay fixed. **New coast** and **New water** work the same way for their domains.
* **Locks → New character** rerolls the common biases for automatic settings. Explicit values remain explicit. A locked character preserves the bias seed while other local draws can still vary.
* **Randomize unlocked** draws a world key and new keys for unlocked domains. A group lock retains the displayed seed and freezes automatic settings at their resolved values. An individual check freezes just that setting. Check Coast and Rock to preserve both while rerolling water.
* **Reset all locks** clears the checks. **Reset to defaults** also clears overrides and restores Auto. Generate applies manually edited inputs. Explicit edits and complete resets take precedence over locks.

Locks apply to randomization. A changed coast affects anchor candidates, geological transitions and landing positions. A changed mountain alters runoff and retention even with water inputs fixed. A water change may affect erosion, cover, local channels and suitability. Locks cannot preserve exact derived geography when upstream inputs change. A matching coast seed and all coastal controls allow immutable mask reuse. The worker re-evaluates downstream fields.
