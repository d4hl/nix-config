# XDG sound themes

`themes/win95` contains the Windows 95 event sounds. `themes/keysounds`
contains a metal pipe sound for `dialog-error`. Both theme descriptors
inherit `freedesktop` for missing events. The per-key samples and service
live in [keysounds](../keysounds/README.md).

## Select a theme

```nix
localModules.dconf.enable = true;
home-manager.users.dahl.localModules.soundTheme.name = "win95";
```

Home Manager links the selected directory to `$XDG_DATA_HOME/sounds/<name>`
and sets `org.gnome.desktop.sound` in dconf. For DMS, enable **Use System Theme**
under **Settings → Sounds** and enable the events you want to hear.
DMS resolves its own set of events, including volume, power, notifications,
and login. Its notification lookup prefers `dialog-information` over
`message` and `dialog-warning` over `message-new-instant` when both exist.

```sh
dconf read /org/gnome/desktop/sound/theme-name
find -L "${XDG_DATA_HOME:-$HOME/.local/share}/sounds/win95" -name '*.oga' | sort
```

The old `dms/sounds/win95` path is a compatibility link for the currently
active Home Manager generation. Remove it after activating the new module
on machines that used the old path.

## Event mapping (Win95 → XDG)

| event | source | comment |
| --- | --- | --- |
| `message` | DING | normal notification |
| `message-new-instant` | CHORD | critical notification |
| `desktop-login` | The Microsoft Sound | session login |
| `power-plug` | DING | AC connected |
| `power-unplug` | DING | AC disconnected |
| `audio-volume-change` | CHIMES | volume up/down |
| `desktop-logout`, `bell`, `complete`, `outcome-success`, `trash-empty` | TADA/CHIMES | additional XDG events |
| `dialog-question` | CHORD | extra |
| `dialog-error` | CHORD | the separate `keysounds` theme supplies the metal pipe sound |

## Sources of the sound files

- Canonical Win95 wavs: [`MCPlayer2015/all-windows-sounds`](https://github.com/MCPlayer2015/all-windows-sounds)
  → `(1995) Windows 95/{CHIMES,CHORD,DING,TADA,The Microsoft Sound}.wav`
  (22050 Hz, mono, 8-bit).
- Full 75-file set incl. the Plus! schemes (Jungle/Musica/Robotz/Utopia):
  `https://lelegofrog.github.io/lelegodlex/win/95/95wavall.zip`
  (index: <https://lelegofrog.github.io/winwav95.html>).
- Complete ready-made XDG themes: `grassmunk/Chicago95` (`sounds/Chicago95`),
  `hidmush86/pengwin98-sound-pack`.

Conversion command used per file:

```sh
ffmpeg -i "DING.WAV" -af "loudnorm=I=-16:TP=-1.5:LRA=11" \
  -ar 48000 -ac 2 -c:a libvorbis -q:a 5 stereo/message.oga
```

⚠️ The Windows 95 sounds are Microsoft copyrighted material — this directory is in a
public repository by the owner's explicit choice.
