# Edit Anywhere

Open a floating Neovim window beside a text field on Omarchy. Start with a blank draft or bring the current selection with you. When the words are right, save with `:wq` and paste them wherever you want.

[![Demo: open Neovim beside a release-note field, change Monday to Friday, then paste the finished sentence](docs/media/demo.gif)](docs/media/demo.mp4)

**In the demo** · `Super+N` opens a draft → `b cw` changes the day → `:wq` copies the result → `Super+V` pastes it. [Watch the MP4](docs/media/demo.mp4)

## Using the draft window

| To… | Use |
| --- | --- |
| Start with an empty buffer | `Super+N` |
| Edit existing text | Select it in the source app, then press `Super+Alt+N` |
| Enlarge the window or restore its size | `Super+Alt+F` (Omarchy maximize toggle) |
| Save, close and copy a nonempty draft | `:wq` |
| Discard the draft, even after an intermediate save | `:cq 42` |
| Insert the result | Focus the destination and press `Super+V` |

Each draft opens in its own 480 × 176 floating window on the current workspace. You can switch windows or workspaces and come back to it. The window opens beside the caret when the app reports its position, beside the field when only its bounds are available, or near the pointer as a fallback.

The selection shortcut asks the source app to **copy**. Your original text stays in place until you paste over it. If the app drops the selection when focus changes, select the passage again before pasting. Drafts have Markdown highlighting and paste as plain text.

## Get started on Omarchy

The supplied shortcuts and window rules use Omarchy’s Hyprland Lua configuration. You’ll need Python 3.9+, Neovim, GNU coreutils, `notify-send`, `wl-clipboard` with `wl-copy --sensitive`, and `xdg-terminal-exec` with a terminal that accepts an application ID. Python GObject bindings for AT-SPI 2 enable caret and field positioning.

Clone the project and open a first draft from a terminal.

```sh
git clone https://github.com/kvazzie/edit-anywhere.git ~/Dev/edit-anywhere
~/Dev/edit-anywhere/edit-anywhere new
```

For floating placement and global shortcuts, add the following to your personal Hyprland Lua bindings. The second argument tells Edit Anywhere how to send **Copy** to the focused app. This example sends `Ctrl+C` to a graphical text field. If your desktop already has a copy callback that handles terminals or alternate layouts, pass that callback here.

```lua
local drafts = os.getenv("HOME") .. "/Dev/edit-anywhere"

local function copy_selection()
  hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "C", state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "C", state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

dofile(drafts .. "/bindings.lua")(drafts .. "/edit-anywhere", copy_selection)
```

## Editor settings and privacy

By default, Neovim skips user configuration and plugins. Swap, ShaDa history, persistent undo and backups are disabled. To use your own configuration, set `EDIT_ANYWHERE_NVIM_CONFIG=1` in the environment that launches the draft. Your plugins and autocommands can then read the text.

Selection import accepts up to 8 MiB of UTF-8 plain text. It rejects offers marked sensitive and stops if it observes another clipboard change during transfer. Wayland does not tell the utility which app supplied the offer, so a concurrent copy can still arrive first. Apps decide what Copy does with an empty selection, and some copy the current line. The finished draft is marked sensitive as a hint to clipboard managers. The source app or clipboard history may retain a copy.

<details>
<summary><strong>Recover or discard an interrupted draft</strong></summary>

Session files live in owner-only directories under `$XDG_RUNTIME_DIR`. Saving and closing normally, or cancelling with `:cq 42`, removes them. A crash or clipboard failure can leave a file at `$XDG_RUNTIME_DIR/edit-anywhere-*/Draft.md` until the runtime directory is cleared, usually at logout.

From the checkout, pass the exact path of **one** recovery file to either command.

```sh
./edit-anywhere edit "/exact/path/to/Draft.md"
./edit-anywhere discard "/exact/path/to/Draft.md"
```

The first command resumes the draft. The second removes it. An open Edit Anywhere session holds a lock that prevents its draft from being discarded.

</details>

## Acknowledgements

Special thanks to the authors of **jacin**. Its Neovim window at the caret inspired the size and placement of our draft window. [jacin on GitHub](https://github.com/garypippi/jacin)

Two other projects shaped the design discussion. **Omapop** showed how selecting text can start a desktop action on Omarchy. **GhostText** showed how a browser field can be edited in an external editor. [Omapop](https://github.com/jondkinney/omapop) · [GhostText](https://github.com/fregante/GhostText)
