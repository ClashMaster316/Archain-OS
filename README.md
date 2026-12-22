<div align="center">

# ⛓️ Archains

### A customized Arch Linux ISO with the Hyprland compositor, tailored for Chains

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black)
![Kitty](https://img.shields.io/badge/Kitty-000000?style=for-the-badge&logo=kitty&logoColor=white)
![Fish](https://img.shields.io/badge/Fish_Shell-4AAE46?style=for-the-badge)
![Starship](https://img.shields.io/badge/Starship-DD0B78?style=for-the-badge&logo=starship&logoColor=white)


https://github.com/user-attachments/assets/d5d18d40-f109-4ff6-b991-87b0a52fd468


</div>

---

## 📑 Contents

- [✨ What's Inside](#-whats-inside)
- [💿 Installation](#-installation)
  - [📦 1. Recombine the ISO](#-1-recombine-the-iso)
  - [🔌 2. Flash and Boot](#-2-flash-and-boot)
  - [🧰 3. Install](#-3-install)
- [🎨 Post-Install Setup](#-post-install-setup)
  - [🐱 Kitty](#-kitty)
  - [🐟 Fish Shell](#-fish-shell)
  - [🚀 Starship Prompt](#-starship-prompt)
  - [📊 Fastfetch Config](#-fastfetch-config)
  - [🌀 Zen Browser Permissions](#-zen-browser-permissions)

---

## ✨ What's Inside

| | Component | Purpose |
|---|---|---|
| 🐧 | **Arch Linux** | The base system |
| 🪟 | **Hyprland** | Dynamic tiling Wayland compositor |
| 🐱 | **Kitty** | GPU-accelerated terminal |
| 🐟 | **Fish** | Friendly interactive shell |
| 🚀 | **Starship** | Fast, minimal prompt |
| 🌀 | **Zen Browser** | Privacy-focused browser (Flatpak) |
| 📊 | **Fastfetch** | System info with a custom logo |
| 🥚 | **eggs + krill** | Live ISO and system installer |

---

## 💿 Installation

### 📦 1. Recombine the ISO

The ISO is distributed in **three parts**. Download all of them into `~/Downloads`, then join them back together:

```bash
cd ~/Downloads
cat Archains.part.0 Archains.part.1 Archains.part.2 > Archains.iso
```

> [!IMPORTANT]
> Make sure all three parts are fully downloaded and kept in the same folder, or the recombined ISO won't boot.

### 🔌 2. Flash and Boot

Flash `Archains.iso` to a USB drive with your preferred tool, then boot from the drive:

- 🔥 [balenaEtcher](https://etcher.balena.io/)
- 🧷 [Ventoy](https://www.ventoy.net/)
- 💾 `dd`

> [!WARNING]
> Flashing erases everything on the USB drive. Back up anything you need first.

### 🧰 3. Install

From the live session, start the installer:

```bash
sudo eggs sysinstall krill
```

---

## 🎨 Post-Install Setup

### Cloning Repository 

Run:

```bash
git clone https://github.com/ClashMaster316/Archain-OS.git
```

Username:
```
ClashMaster316
```

Password:

```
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
```

### 🐱 Kitty

Open the Kitty config file:

```bash
nvim ~/.config/kitty/kitty.conf
```

Then paste in the configuration below.

<details>
<summary>📋 <b>Click to expand the full <code>kitty.conf</code></b></summary>

```conf
# vim:fileencoding=utf-8:ft=conf

# Font family. You can also specify different fonts for the
# bold/italic/bold-italic variants. By default they are derived automatically,
# by the OSes font system. Setting them manually is useful for font families
# that have many weight variants like Book, Medium, Thick, etc. For example:
# font_family Operator Mono Book
# bold_font Operator Mono Thick
# bold_italic_font Operator Mono Medium
# font_family      Input Mono
font_family      FreeMono
italic_font      auto
bold_font        auto
bold_italic_font auto

# Font size (in pts)
font_size        14.0

# The foreground color
foreground       #c0b18b

# The background color
background       #151515

# The foreground for selections
selection_foreground #2f2f2f

# The background for selections
selection_background #d75f5f

# Opacity
background_opacity 0.8

# The cursor color
cursor           #8fee96

# The cursor shape can be one of (block, beam, underline)
shell_integration no-cursor
cursor_shape block

# The interval (in seconds) at which to blink the cursor. Set to zero to
# disable blinking.
cursor_blink_interval     0.5

# Stop blinking cursor after the specified number of seconds of keyboard inactivity. Set to
# zero or a negative number to never stop blinking.
cursor_stop_blinking_after 15.0

# Number of lines of history to keep in memory for scrolling back
scrollback_lines 2000

# Program with which to view scrollback in a new window. The scrollback buffer is passed as
# STDIN to this program. If you change it, make sure the program you use can
# handle ANSI escape sequences for colors and text formatting.
scrollback_pager less +G -R

# Wheel scroll multiplier (modify the amount scrolled by the mouse wheel)
wheel_scroll_multiplier 5.0

# The interval between successive clicks to detect double/triple clicks (in seconds)
click_interval 0.5

# Characters considered part of a word when double clicking. In addition to these characters
# any character that is marked as an alpha-numeric character in the unicode
# database will be matched.
select_by_word_characters :@-./_~?&=%+#

# Hide mouse cursor after the specified number of seconds of the mouse not being used. Set to
# zero or a negative number to disable mouse cursor hiding.
mouse_hide_wait 0.0

# The enabled window layouts. A comma separated list of layout names. The special value * means
# all layouts. The first listed layout will be used as the startup layout.
# For a list of available layouts, see the file layouts.py
enabled_layouts *

# If enabled, the window size will be remembered so that new instances of kitty will have the same
# size as the previous instance. If disabled, the window will initially have size configured
# by initial_window_width/height, in pixels.
remember_window_size   no
initial_window_width   640
initial_window_height  400

# Delay (in milliseconds) between screen updates. Decreasing it, increases fps
# at the cost of more CPU usage. The default value yields ~100fps which is more
# that sufficient for most uses.
# repaint_delay    10
repaint_delay    10

# Delay (in milliseconds) before input from the program running in the terminal
# is processed. Note that decreasing it will increase responsiveness, but also
# increase CPU usage and might cause flicker in full screen programs that
# redraw the entire screen on each loop, because kitty is so fast that partial
# screen updates will be drawn.
input_delay 3

# Visual bell duration. Flash the screen when a bell occurs for the specified number of
# seconds. Set to zero to disable.
visual_bell_duration 0.0

# Enable/disable the audio bell. Useful in environments that require silence.
enable_audio_bell yes

# The program with which to open URLs that are clicked on. The special value "default" means to
# use the operating system's default URL handler.
open_url_with default

# The value of the TERM environment variable to set
term xterm-kitty

# The width (in pts) of window borders. Will be rounded to the nearest number of pixels based on screen resolution.
window_border_width 0

window_margin_width 15

# The color for the border of the active window
active_border_color #ffffff

# The color for the border of inactive windows
inactive_border_color #cccccc

# Tab-bar colors
active_tab_foreground #000
active_tab_background #eee
inactive_tab_foreground #444
inactive_tab_background #999


# The 16 terminal colors. There are 8 basic colors, each color has a dull and
# bright version.

# black
color0   #2f2f2f
color8   #555555

# red
color1   #d75f5f
color9   #d75f5f

# green
color2    #d4d232
color10   #8fee96

# yellow
color3    #af865a
color11   #cd950c

# blue
color4   #22c3a1
color12  #22c3a1

# magenta
color5   #775759
color13  #775759

# cyan
color6   #84edb9
color14  #84edb9

# white
color7   #c0b18b
color15  #d8d8d8

# Key mapping
# For a list of key names, see: http://www.glfw.org/docs/latest/group__keys.html
# For a list of modifier names, see: http://www.glfw.org/docs/latest/group__mods.html
# You can use the special action no_op to unmap a keyboard shortcut that is
# assigned in the default configuration.

# Clipboard
map super+v             paste_from_clipboard
map ctrl+shift+s        paste_from_selection
map super+c             copy_to_clipboard
map shift+insert        paste_from_selection

# Scrolling
map ctrl+shift+up        scroll_line_up
map ctrl+shift+down      scroll_line_down
map ctrl+shift+k         scroll_line_up
map ctrl+shift+j         scroll_line_down
map ctrl+shift+page_up   scroll_page_up
map ctrl+shift+page_down scroll_page_down
map ctrl+shift+home      scroll_home
map ctrl+shift+end       scroll_end
map ctrl+shift+h         show_scrollback

# Window management
map super+n             new_os_window
map super+w             close_window
map ctrl+shift+enter    new_window
map ctrl+shift+]        next_window
map ctrl+shift+[        previous_window
map ctrl+shift+f        move_window_forward
map ctrl+shift+b        move_window_backward
map ctrl+shift+`        move_window_to_top
map ctrl+shift+1        first_window
map ctrl+shift+2        second_window
map ctrl+shift+3        third_window
map ctrl+shift+4        fourth_window
map ctrl+shift+5        fifth_window
map ctrl+shift+6        sixth_window
map ctrl+shift+7        seventh_window
map ctrl+shift+8        eighth_window
map ctrl+shift+9        ninth_window
map ctrl+shift+0        tenth_window

# Tab management
map ctrl+shift+right    next_tab
map ctrl+shift+left     previous_tab
map ctrl+shift+t        new_tab
map ctrl+shift+q        close_tab
map ctrl+shift+l        next_layout
map ctrl+shift+.        move_tab_forward
map ctrl+shift+,        move_tab_backward

# Miscellaneous
map ctrl+shift+up      increase_font_size
map ctrl+shift+down    decrease_font_size
map ctrl+shift+backspace restore_font_size

# Symbol mapping (special font for specified unicode code points). Map the
# specified unicode codepoints to a particular font. Useful if you need special
# rendering for some symbols, such as for Powerline. Avoids the need for
# patched fonts. Each unicode code point is specified in the form U+<code point
# in hexadecimal>. You can specify multiple code points, separated by commas
# and ranges separated by hyphens. symbol_map itself can be specified multiple times.
# Syntax is:
#
# symbol_map codepoints Font Family Name
#
# For example:
#
#symbol_map U+E0A0-U+E0A2,U+E0B0-U+E0B3 PowerlineSymbols
# hide_window_decorations yes
hide_window_decorations titlebar-only
macos_option_as_alt no

# Change the color of the kitty window's titlebar on macOS. A value of "system"
# means to use the default system color, a value of "background" means to use
# the default background color and finally you can use an arbitrary color, such
# as #12af59 or "red".
macos_titlebar_color background

allow_remote_control yes

macos_traditional_fullscreen yes
```

</details>

### 🐟 Fish Shell

Set Fish as your default shell:

```bash
sudo chsh -s /usr/bin/fish
```

> [!TIP]
> Log out and back in for the new default shell to take effect.

### 🚀 Starship Prompt

Install [Starship](https://starship.rs):

```fish
curl -sS https://starship.rs/install.sh | sh
```

Then enable it in Fish by adding this line to `~/.config/fish/config.fish`:

```fish
starship init fish | source
```

### 📊 Fastfetch Config

**1. Create the config directory**

```fish
mkdir -p ~/.config/fastfetch/images
```

**2. Open the config file**

```fish
nano ~/.config/fastfetch/config.jsonc
```

**3. Paste in the following**

```jsonc
{
    "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
    "logo": {
    	"source": "~/.config/fastfetch/images/logo.png",
    	"type": "kitty",
      	"height": 20,
      	"padding": {
    		"top": 1
      	}
    },
    "display": {
          "separator": " ➜  "
    },
    "modules": [
        "break",
        "break",
        "break",
         {
            "type": "os",
            "key": "OS   ",
            "keyColor": "31",  // = color1
        },
        {
            "type": "kernel",
            "key": " ├  ",
            "keyColor": "31",
        },
        {
            "type": "packages",
            "format": "{} (pacman)",
            "key": " ├ 󰏖 ",
            "keyColor": "31",  
        },
        {
            "type": "shell",
            "key": " └  ",
            "keyColor": "31", 
        },
        "break",
        {
            "type": "wm",
            "key": "WM   ",
            "keyColor": "32", 
        },
        {
            "type": "wmtheme",
            "key": " ├ 󰉼 ",
            "keyColor": "32",
        },
        {
            "type": "icons",
            "key": " ├ 󰀻 ",
            "keyColor": "32",
        },
        {
            "type": "cursor",
            "key": " ├  ",
            "keyColor": "32", 
        },
        {
            "type": "terminal",
            "key": " ├  ",
            "keyColor": "32",
        },
        {
            "type": "terminalfont",
            "key": " └  ",
            "keyColor": "32", 
        },
        "break",
        {
            "type": "host",
            "format": "{5} {1} Type {2}",
            "key": "PC   ",
            "keyColor": "33",
        },
        {
            "type": "cpu",
            "format": "{1} ({3}) @ {7} GHz",
            "key": " ├  ",
            "keyColor": "33",
        },
        {
            "type": "gpu",
            "format": "{1} {2} @ {12} GHz",            
            "key": " ├ 󰢮 ",
            "keyColor": "33",
        },
        {
            "type": "memory",
            "key": " ├  ",
            "keyColor": "33",
        },
        {
            "type": "swap",
            "key": " ├ 󰓡 ",
            "keyColor": "33",
        },
        {
            "type": "disk",
            "key": " └ 󰋊 ",
            "keyColor": "33",
        },
        "break",
        "break",
    ]
}
```

**4. Add your logo**

1. 🖼️ Download a `.png` image you like
2. 📂 Move it into `~/.config/fastfetch/images/`
3. ✏️ Rename it to `logo.png`

> [!NOTE]
> The icons in the config use [Nerd Font](https://www.nerdfonts.com/) glyphs, so make sure your terminal font is a Nerd Font or they'll show as empty boxes.

Run `fastfetch` to see the result. 🎉


### 🌀 Zen Browser Permissions

If Zen Browser says files are downloaded but they don't appear in your Downloads folder, it may be a **Flatpak filesystem permission** issue.

#### 🩹 Solution

Run this command in your terminal:

```fish
flatpak override --user --filesystem=xdg-download:rw app.zen_browser.zen

flatpak override --user \
        --filesystem=xdg-download \
        --filesystem=~/Downloads \
        app.zen_browser.zen
```

This grants Zen Browser read and write access to your **Downloads folder only**.

#### 📝 Notes

- ✅ Only grants access to your Downloads folder
- ❌ Does **not** grant access to your entire home directory
- ❌ Does **not** grant access to all files and folders
- 🔄 Restart Zen Browser after running the command

That's it! Your downloads should now appear in your normal Downloads folder. 🎉

---

<div align="center">

Made with ⛓️ for Chains

</div>

