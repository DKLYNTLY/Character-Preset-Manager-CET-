<h1 align="center">V'S PRESET MANAGER</h1>

<p align="center"><sub>Formerly Character Preset Manager (CET). Same mod, new name.</sub></p>

<p align="center"><strong>Your ACU presets work here. No ACU needed.</strong><br>
<em>Save, load, search, and organize your character's looks in Cyberpunk 2077, with folders, tags, favorites, notes, Undo, and Trash.</em></p>

<p align="center">
  <a href="https://www.nexusmods.com/cyberpunk2077/mods/31886?tab=files"><strong>DOWNLOAD</strong></a>
  • <a href="https://discord.com/invite/mUGHmQxHG8"><strong>DISCORD (help and bug reports)</strong></a>
  • <a href="CHANGELOG.md"><strong>CHANGELOG</strong></a>
</p>

<p align="center"><strong>Current version: 4.1.1</strong> · For Cyberpunk 2077 <strong>patch 2.51</strong></p>

<p align="center">
  <a href="https://ko-fi.com/A3G129JCLF"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi"></a>
</p>

<p align="center">If you enjoy my mods, you can support my work through Ko-fi.</p>

## Contents

- [Coming from ACU?](#coming-from-acu)
- [What you get](#what-you-get)
- [Requirements](#requirements)
- [Install](#install)
- [How to use it](#how-to-use-it)
- [Something not working?](#something-not-working)
- [Compatibility](#compatibility)
- [Reference](#reference)
- [Questions](#questions)
- [License and credits](#license-and-credits)

---

## Coming from ACU?

> [!IMPORTANT]
> **Uninstall the ACU mod, but keep your ACU preset files.** Running both mods at the same time is not supported.

1. Copy your ACU presets somewhere safe. They are in:

   ```text
   bin/x64/plugins/cyber_engine_tweaks/mods/AppearanceChangeUnlocker/character-presets
   ```

2. Uninstall ACU, then install this mod and its four [requirements](#requirements).
3. Put your presets back in that same folder. Create the folder if it's gone.
4. Start the game. Your presets appear under **ACU Presets** in the Advanced Preset Manager. Select **Refresh** if one is missing.

Your original ACU files are never changed. Check each look before confirming, because older ACU presets can point at different options if your character mods changed. Then **save it under a new name** to give it notes, tags, and favorites.

---

## What you get

- **Loads ACU presets** without ACU installed.
- **Save and load** vanilla, CC, and CCXL appearance choices in one click.
- **Search** by preset name, folder, or tag.
- **Organize** with folders, favorites, notes, tags, rename, and copy.
- **Undo Last Load** if a preset isn't what you wanted.
- **Trash** so deleted presets can be restored.
- **Hotkey** to open the full character editor anywhere.
- **Randomize** your look and choose which parts can change.
- **Minimize** the panel so it doesn't cover your character.
- **Voice switch (experimental)** changes V's voice after the game has started.
- **Body type switch (experimental)** changes V's body the next time you load a save.

| | ACU | V's Preset Manager |
|---|:---:|:---:|
| Save and load presets | ✓ | ✓ |
| Reads ACU preset files | ✓ | ✓ (ACU not needed) |
| Search by name, folder, or tag | | ✓ |
| Folders, favorites, notes, tags | Male/female folders | ✓ |
| Undo Last Load | | ✓ |
| Trash with restore | | ✓ |
| Hotkey to open the editor anywhere | | ✓ |
| Randomize | ✓ | ✓ with category choices |
| Change voice | ✓ | ✓ (experimental) |

<sub>ACU column based on ACU's Nexus page as of December 2026.</sub>

[![Watch the V's Preset Manager showcase](https://img.youtube.com/vi/zxrJ2Ryq-G8/hqdefault.jpg)](https://www.youtube.com/watch?v=zxrJ2Ryq-G8)

---

## Requirements

Install all four. Most "it doesn't show up" reports come from one of these being missing or out of date.

- [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) **1.38.0 or newer**
- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) **1.31.0 or newer**
- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511) **0.5.32 or newer**
- [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) **1.21.1 or newer**

> [!WARNING]
> Patch 2.51 needs updated frameworks. Use versions that say they support 2.51. Older ones can stop the game or this mod from loading. After any game patch, wait for these four to update before playing.

---

## Install

1. Install the four [requirements](#requirements).
2. Install this mod with your mod manager, or extract the ZIP into your main `Cyberpunk 2077` folder.
3. Start the game and set your CET overlay key if asked.
4. Open character creation or an apartment mirror. The Preset Manager panel appears on the left.

<details>
<summary><strong>Update from an older version</strong></summary>

> [!CAUTION]
> Don't just overwrite the old files. Old scripts can stay behind and break things.

1. Close the game.
2. Back up the `Character Presets` and `Data` folders inside the mod's CET folder. Since 4.1.1 that folder is named `V’s Preset Manager`. Older versions used `Character Preset Manager (CET)`.
3. Delete these two folders from your game directory:

   ```text
   r6/scripts/CharacterPresetManager
   red4ext/plugins/CharacterPresetManager
   ```

   If you're updating from 4.1.1 or later, also delete `bin/x64/plugins/cyber_engine_tweaks/mods/V’s Preset Manager`, then put your backed-up `Character Presets` and `Data` folders back into it after step 4.

4. Install the new version, and update the four requirements if needed.
5. Start the game.

**Coming from a version before 4.1.1?** Leave the old `Character Preset Manager (CET)` folder where it is. Each time the game starts or you select **Refresh**, the mod imports presets from that folder into the new `V’s Preset Manager` folder, the same way it imports ACU presets. It never overwrites a preset that's already there, and presets you trash stay gone. On the first start, it also copies your Trash, backups, and settings once, turns the old copy off, and leaves a note inside it. Once your presets look right, you can delete the old folder. CET saves key bindings by folder name, so set **Open Full Appearance Editor** again under **Bindings**.

Older CPM presets upgrade themselves the first time you open an editor with the matching body type. The original is backed up first. See [Upgrading older CPM presets](#upgrading-older-cpm-presets).

</details>

---

## How to use it

There are two menus:

- **Preset Manager**: the panel on the left of the character editor. Use it for quick loading and saving.
- **Advanced Preset Manager**: opens with your CET overlay key. Use it for folders, tags, notes, ACU presets, Trash, and settings.

| To do this | Do this |
|---|---|
| Load a preset | Click its name. |
| Save a new preset | Type a name and select **Save Preset**. |
| Update a preset | Load it, select **Update**, then **Confirm**. Or type its exact name in its folder, select **Save Preset**, then **Confirm Overwrite**. |
| Rename a preset | Select it, type the new name in the name box, and select **Rename**. |
| Copy, favorite, tag, or add notes | Select the preset in the Advanced Preset Manager and open **Advanced Preset Actions**. |
| Delete a preset | Select **Move Preset to Trash**. Restore it later from **Permanently Delete or Restore**. |
| Undo a load | Select **Undo Last Load** before you confirm the editor. |
| Get the panel out of the way | Select **Minimize** to shrink it to its title bar and **Show** to bring it back. It remembers your choice. |
| Open the editor anywhere | In the CET overlay, open **Bindings** and set a key for **Open Full Appearance Editor**. You can also select **Character Creator** at the top of the Advanced Preset Manager. |

> [!NOTE]
> Loading a preset never changes your body or voice. To change them, use the experimental voice and body type switches below.

<details>
<summary><strong>Screenshots</strong></summary>

**Preset Manager (in the editor)**

![Preset Manager in the character customization screen](https://raw.githubusercontent.com/DKLYNTLY/Character-Preset-Manager-CET-/34244e2f4fc334dbf0016fc4fd5a2ff976958d3b/images/Simple%20Menu.png)

**Advanced Preset Manager (CET overlay)**

![Advanced Preset Manager](https://raw.githubusercontent.com/DKLYNTLY/Character-Preset-Manager-CET-/34244e2f4fc334dbf0016fc4fd5a2ff976958d3b/images/Advanced%20Menu.gif)

**Apartment mirror (full customization)**

![Full character customization options in an apartment mirror](https://raw.githubusercontent.com/DKLYNTLY/Character-Preset-Manager-CET-/34244e2f4fc334dbf0016fc4fd5a2ff976958d3b/images/Mirror.gif)

</details>

<details>
<summary><strong>Switch V's voice (experimental)</strong></summary>

The game's **Voice Tone** choice only works during new-game character creation. This mod lets you change it later. The switch is on by default.

1. Save your game.
2. In CET, select **Settings**. Under **Voice**, select **Switch to Male Voice** or **Switch to Female Voice**, then **Confirm Voice Switch**. You can also use **Voice Tone** at the top of the editor's list, which plays a sample when it changes.
3. If you used the editor, confirm your changes there. Then save, and load that save right away.

If you back out of the editor, your original voice comes back. The CET button is blocked while the editor is open and during conversations or scenes. To turn the switch off, clear **Allow voice switching** in **Settings**.

*Romance options check V's voice, so a romance that is in progress may end or become unavailable. Quest choices you already made stay the same. Keep a save from before the switch so you can go back.*

</details>

<details>
<summary><strong>Switch V's body type (experimental)</strong></summary>

The game locks V's body type once a new game starts. This switch changes the body that the game builds the next time you load a save. It is off until you turn it on.

1. Make a separate save, so you can go back.
2. In CET, select **Settings**, turn on **Allow body type switching** under **Body Type**, and select **Switch to Masculine Body** or **Switch to Feminine Body**. Then select **Confirm Body Switch**. If the editor is open, the switch waits and happens about two seconds after you leave it.
3. Save your game, then load that save. V looks the same until you load.
4. Your old face and body choices may not fit the new body. Load a preset made for that body, or fix it in the editor.

The switch waits while the editor is open, and it is blocked during scenes and fights. It changes body type only, so use the voice switch if you want the voice to match.

*Romances and a few scenes check V's body, so some may change or end. Clothing and cyberware can look wrong until you load. This works the same way save editors change body type, so it carries the same risks.*

</details>

---

## Something not working?

<details>
<summary><strong>The menu doesn't appear, buttons don't respond, or it says "connecting to preset library"</strong></summary>

1. Make sure all four requirements are installed and up to date for your game version.
2. If you updated this mod, follow [Update from an older version](#install). Leftover old scripts cause this.
3. Fully restart the game.
4. Still stuck? Close the game, delete the `r6/cache` folder, and verify your game files in Steam, GOG, or Epic.

</details>

<details>
<summary><strong>My presets don't show up</strong></summary>

- Your own presets go in:

  ```text
  bin/x64/plugins/cyber_engine_tweaks/mods/V’s Preset Manager/Character Presets
  ```

- ACU presets go in the ACU folder from [Coming from ACU?](#coming-from-acu).
- Select **Refresh** in the Advanced Preset Manager after adding files.
- Check **Settings → Preset Library → Visibility**. **Filter by body** hides presets made for the other body type and presets with an unknown body. Switch to **Show all presets** to see them.

</details>

<details>
<summary><strong>The game loads forever after I confirm my changes</strong></summary>

Your clothes or wardrobe outfit can cause this. Before opening the editor, take your clothes off and select **No Outfit** in the wardrobe. Put everything back on afterward.

</details>

<details>
<summary><strong>Old hair or cyberware is still visible after loading</strong></summary>

This happens in some load sequences and the cause isn't known yet. Always check your character before confirming. Select **Undo Last Load** or **Back** if it looks wrong. If you report it, include a screenshot and the preset name.

</details>

<details>
<summary><strong>Some choices didn't load (eye color, eyelashes, CCXL options)</strong></summary>

A choice only loads if the option still exists in your installed mods. Missing ones are skipped and left unchanged, and the panel shows a warning. Reinstall the character mod the preset was made with, then load it again.

</details>

<details>
<summary><strong>A deleted ACU preset keeps coming back</strong></summary>

The original file is still in the ACU presets folder, so it gets imported again. Move the original out of that folder, then delete it in the menu.

</details>

<details>
<summary><strong>"Redscript compilation failed"</strong></summary>

The error can name this mod even when another mod is the cause. Check the log before removing anything.

1. Open `r6/logs/redscript_rCURRENT.log` in your game folder and look for errors.
2. Update or reinstall the four requirements.
3. Look for outdated or duplicate mods, including Virtual Atelier.
4. Remove **cybercmd** if you have it.
5. Close the game, delete `r6/cache`, and verify your game files.
6. Still failing? Disable your redscript mods in small groups to find the one causing it.

</details>

<details>
<summary><strong>Report a bug</strong></summary>

Post on [Discord](https://discord.com/invite/mUGHmQxHG8) with:

- What happened and how to make it happen again.
- The preset name and a screenshot, if it's about how your character looks.
- Your `Activity.log`. Select **Log** at the top of the Advanced Preset Manager to copy it, or find it at:

  ```text
  bin/x64/plugins/cyber_engine_tweaks/mods/V’s Preset Manager/Data/Logs/Activity.log
  ```

Extra details that help:

- **Appearance problems:** turn on **Settings → Diagnostics → Detailed appearance tracing**, repeat the problem, then turn it off again.
- **Missing or wrong choices:** after loading finishes, select **Log → Technical Details → Export Option Catalog** and send the file from `Data/Logs`. A big list may pause the game briefly. The export only reads customization fields, never player or save names, and redacts full file paths.
- **ACU import, folder, or CET opening problems:** include your **RED4ext log**. If it says the native file service stopped, fully restart the game.
- **Crashes or a stuck color picker:** include your other character creator mods and any crash report.

</details>

---

## Compatibility

- ✅ EKT Custom Character Creator: compatible
- ✅ CCXL customization mods: supported when the saved choices exist in your installed mods
- ❌ Appearance Change Unlocker (ACU): incompatible. Uninstall it and keep its presets.
- ❌ Character Customization Anywhere: incompatible. This mod already includes an open-anywhere hotkey.

---

## Reference

<details>
<summary><strong>Which ACU presets are supported</strong></summary>

Older ACU text and JSON presets, and **ACU 4.1.1 version-2 files** with a `// ACU-PRESET` header. Version-3 files with that header are not supported.

Version-2 choices load only when their names match exactly one installed option. Choices that can't be matched stay unchanged. Older ACU presets may store only option numbers, so changed character mods can change what they select.

Imported ACU files are read-only. Save the look under a new name to use notes, tags, and favorites.

</details>

<details>
<summary><strong>Upgrading older CPM presets</strong></summary>

New presets use readable **format 9** files. Older CPM presets upgrade automatically when you open an editor with the matching body type: male presets need a male editor, female presets need a female editor.

Each original is backed up first, and backups are never deleted automatically:

```text
Data/Recovery/Preset Upgrades/<batch>/<original preset path>.preset
```

Names, folders, notes, tags, favorites, and creation dates are kept, and an upgrade note is added.

If a preset has no clear body type, open **Advanced Preset Manager → Presets needing a body type** and choose the body it was made for. Ignore its name or voice.

If nothing can be upgraded, or the backup fails, the original stays as it was. The Activity Log says why. Make sure the full update is installed, including the **RED4ext DLL**, then select **Refresh**.

To restore an original: close the game and copy the backup over the matching file in `Character Presets`. Keep the backup, because the old file will upgrade again on the next run.

</details>

<details>
<summary><strong>Body filtering</strong></summary>

Each preset is marked **Male**, **Female**, or **Unknown**. This is the body type, not the voice, and it never changes your character. Change what's shown in **Settings → Preset Library → Visibility**. Presets known to be for the other body can't be loaded, even when shown.

</details>

<details>
<summary><strong>Folders and sharing</strong></summary>

Folders you make in the Advanced Preset Manager (**Folders**) only organize the menu. They don't create Windows folders. Copying a folder copies everything inside it. **Remove Folder, Keep Presets** moves its contents up one level.

Folders you add yourself inside `Character Presets` show as **Imported**. Renaming them in the menu doesn't rename them on disk. Use normal folders, at most 12 levels deep. Folder links (shortcuts) aren't supported.

To share a preset, send its `.preset` file. To install one, put it in `Character Presets` and select **Refresh**. Folder sharing and `.cpmfolder` files were removed in 4.1.0.

</details>

<details>
<summary><strong>Undo and Trash</strong></summary>

**Undo Last Load** keeps one snapshot of how you looked before the last load, saved in `Data/Recovery/LastAppearance.preset`. Older files in `Data/Recovery/Appearance History` are left alone.

Restore trashed presets and folders from **Permanently Delete or Restore**. If the name is taken, "Copy" is added. **Empty Trash Permanently** can't be undone.

</details>

<details>
<summary><strong>Settings</strong></summary>

Select **Settings** at the top of the Advanced Preset Manager. **Preset Sort Order** sorts by name or last changed. **Preset Visibility** switches body filtering. **Detailed appearance tracing** is for bug reports only, so turn it off afterward. **Voice** and **Body Type** hold the experimental switches.

</details>

<details>
<summary><strong>File limits and caches</strong></summary>

Preset files are limited to **1 MiB** and **4,096 format 9 option records**. During a session, CPM reuses unchanged body checks and ACU conversions, and caches up to **4 MiB** of parsed preset source. Restarting the game clears these caches.

</details>

---

## Questions

**Can I have your preset?**
No.

**Can it change my voice?**
Yes. Use the experimental voice switch in **Settings → Voice**. Loading a preset never changes your voice.

**Can it change my body type?**
Yes. Turn on the experimental body type switch in **Settings → Body Type**. It takes effect the next time you load a save. Keep a save from before you switch.

**Do I need ACU?**
No. Uninstall it. This mod reads ACU preset files by itself.

**Will uninstalling the game remove my presets?**
Presets live inside the game folder, so back up `Character Presets` and `Data` before you uninstall or reinstall.

---

## License and credits

### License

© Dnydd (formerly known as dklyntly). All Rights Reserved.

You may edit configuration files and share your own presets. Public and private modpacks may include unmodified official releases with credit, the official link, the license, and original notices.

For other uses, permissions, and exceptions, refer to the [full license](LICENSE).

### Credits

ChatGPT helped me with this mod. I wrote the code myself.

- [PotatoOfDoom](https://www.nexusmods.com/cyberpunk2077/mods/3850) for ACU, which came before this mod.
- [keanuWheeze](https://www.nexusmods.com/cyberpunk2077/mods/3930) for Character Customization Anywhere, which inspired the customization hotkey.
- **yamashi and contributors** — [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107)
- **WopsS and contributors** — [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)
- **jac3km4 and contributors** — [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)
- **psiberx and contributors** — [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780)

Thanks to CD Projekt Red for Cyberpunk 2077, and to everyone who has tested the mod, reported problems, or shared feedback.
