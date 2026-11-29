# Edit Anywhere

A global Neovim draft window for Omarchy. The default terminal opens in the current workspace using a compact 480 × 176 floating window beside the text caret. When only field bounds are available it opens beside the field. If the application does not expose usable coordinates, it opens near the mouse pointer. The window fits inside the monitor’s work area. You can switch windows or workspaces and return to the same editor session.

| Action | Shortcut |
| --- | --- |
| Start a new draft | Super + N |
| Copy selected text into a new draft | Super + Alt + N |
| Enlarge the draft or restore its compact position (Omarchy maximize toggle) | Super + Alt + F |
| Save, close, and copy the result | `:wq` |
| Cancel, including after an intermediate save | `:cq 42` |
| Paste in your chosen field | Super + V |

Each invocation opens a separate Markdown draft. Saving and closing with `:wq` copies the result if it is nonempty and has been saved during the session.

## Privacy and recovery

Drafts live in owner-only directories under `$XDG_RUNTIME_DIR`. The default Neovim session skips user configuration and plugins and disables swap, ShaDa, persistent undo and backups. To load your own configuration, set `EDIT_ANYWHERE_NVIM_CONFIG=1` in the launch environment. Plugins and autocommands then have access to the draft.

Selection import accepts up to 8 MiB of UTF-8 plain text. It rejects clipboard offers marked sensitive and stops if another clipboard change is observed during the transfer. Wayland clipboard offers do not identify the originating application to this utility. A concurrent copy can win the race to supply the first offer after the shortcut. The source application's Copy and your clipboard manager can also keep copies. The finished draft is marked sensitive as a hint to clipboard managers.

Normal completion and cancellation remove the session files. A crash or a clipboard failure may leave a recovery file at `$XDG_RUNTIME_DIR/edit-anywhere-*/Draft.md` until the runtime directory is cleared, usually at logout. Run `./edit-anywhere edit "/exact/path/to/Draft.md"` in a terminal to resume a recovery draft under the same lock. To remove one abandoned draft, pass its exact path to `./edit-anywhere discard`. An editor launched by this tool holds a lock that prevents this command from deleting its draft.

## Local setup

Requires Hyprland with Omarchy’s Lua bindings, Python 3.9+, Neovim, xdg-terminal-exec, wl-clipboard with `--sensitive` support, GNU coreutils and notify-send. Caret placement uses optional Python GObject bindings for AT-SPI 2. Run `./edit-anywhere new` to open a blank draft directly.

Load the bindings from your personal Hyprland bindings file. The second argument is the same function that performs Copy on your desktop. Substitute your checkout path and the Copy callback defined by your configuration.

```lua
local drafts = os.getenv("HOME") .. "/Dev/edit-anywhere"
dofile(drafts .. "/bindings.lua")(drafts .. "/edit-anywhere", clipboard_key("code:54", true))
```

The selection shortcut asks the source application to copy. Apps control what Copy does, including whether it copies a line when nothing is selected. If no new clipboard offer appears, the command reports an error. Finishing a draft places its text on the clipboard for manual paste.
