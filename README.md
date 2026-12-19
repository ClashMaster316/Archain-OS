# Archains
Customized Arch Linux with Hyprland for Chains

Archains is a customized Arch Linux setup featuring the Hyprland Wayland compositor, along with personalized terminal aesthetics, shell configurations, and a streamlined desktop experience.

## 📀 Combining ISO Parts

If the ISO image is distributed in multiple parts, combine them into a single ISO file before proceeding.

### Run the following command:

    bash
    cd ~/Downloads

    cat Archains.part.0 Archains.part.1 Archains.part.2 > Archains-recovered.iso


This will generate Archains-recovered.iso in your Downloads directory.

💿 Flash ISO to USB and Boot

Once the ISO has been recovered, flash it to a USB drive and boot your system using the USB.

To start the installation process, run:

bash
sudo eggs sysinstall krill


Follow the on-screen instructions to proceed with the installation.

Note: Make sure your important data is backed up before installing the operating system.
🐱 Kitty Terminal Customization

Archains uses a customized Kitty terminal configuration with a personalized color scheme, FreeMono font, keyboard shortcuts, and window management settings.

1. Open Kitty Configuration
bash
sudo nvim ~/.config/kitty/kitty.conf

2. Add the Following Configuration

Replace the existing configuration with the following:

conf
# vim:fileencoding=utf-8:ft=conf

# Font Configuration
font_family      FreeMono
italic_font      auto
bold_font        auto
bold_italic_font auto
font_size        14.0

# Color Configuration
foreground       #c0b18b
background       #151515

selection_foreground #2f2f2f
selection_background #d75f5f

cursor           #8fee96
shell_integration no-cursor
cursor_shape block

# Cursor Behavior
cursor_blink_interval 0.5
cursor_stop_blinking_after 15.0

# Scrollback Configuration
scrollback_lines 2000
scrollback_pager less +G -R
wheel_scroll_multiplier 5.0

# Mouse Configuration
click_interval 0.5
select_by_word_characters :@-./_~?&=%+#
mouse_hide_wait 0.0

# Window Layout
enabled_layouts *

remember_window_size no
initial_window_width 640
initial_window_height 400

# Performance
repaint_delay 10
input_delay 3

# Bell Configuration
visual_bell_duration 0.0
enable_audio_bell yes

# Terminal Configuration
open_url_with default
term xterm-kitty

# Window Borders and Margins
window_border_width 0
window_margin_width 15

active_border_color #ffffff
inactive_border_color #cccccc

# Tab Bar Colors
active_tab_foreground #000
active_tab_background #eee
inactive_tab_foreground #444
inactive_tab_background #999

# Terminal Color Palette

# Black
color0  #2f2f2f
color8  #555555

# Red
color1  #d75f5f
color9  #d75f5f

# Green
color2  #d4d232
color10 #8fee96

# Yellow
color3  #af865a
color11 #cd950c

# Blue
color4  #22c3a1
color12 #22c3a1

# Magenta
color5  #775759
color13 #775759

# Cyan
color6  #84edb9
color14 #84edb9

# White
color7  #c0b18b
color15 #d8d8d8

# Keyboard Shortcuts

# Clipboard
map super+v paste_from_clipboard
map ctrl+shift+s paste_from_selection
map super+c copy_to_clipboard
map shift+insert paste_from_selection

# Scrolling
map ctrl+shift+up scroll_line_up
map ctrl+shift+down scroll_line_down
map ctrl+shift+k scroll_line_up
map ctrl+shift+j scroll_line_down
map ctrl+shift+page_up scroll_page_up
map ctrl+shift+page_down scroll_page_down
map ctrl+shift+home scroll_home
map ctrl+shift+end scroll_end
map ctrl+shift+h show_scrollback

# Window Management
map super+n new_os_window
map super+w close_window
map ctrl+shift+enter new_window
map ctrl+shift+] next_window
map ctrl+shift+[ previous_window
map ctrl+shift+f move_window_forward
map ctrl+shift+b move_window_backward
map ctrl+shift+` move_window_to_top

map ctrl+shift+1 first_window
map ctrl+shift+2 second_window
map ctrl+shift+3 third_window
map ctrl+shift+4 fourth_window
map ctrl+shift+5 fifth_window
map ctrl+shift+6 sixth_window
map ctrl+shift+7 seventh_window
map ctrl+shift+8 eighth_window
map ctrl+shift+9 ninth_window
map ctrl+shift+0 tenth_window

# Tab Management
map ctrl+shift+right next_tab
map ctrl+shift+left previous_tab
map ctrl+shift+t new_tab
map ctrl+shift+q close_tab
map ctrl+shift+l next_layout
map ctrl+shift+. move_tab_forward
map ctrl+shift+, move_tab_backward

# Font Size
map ctrl+shift+up increase_font_size
map ctrl+shift+down decrease_font_size
map ctrl+shift+backspace restore_font_size

# Window Decorations
hide_window_decorations titlebar-only

# macOS Settings
macos_option_as_alt no
macos_titlebar_color background
macos_traditional_fullscreen yes

# Remote Control
allow_remote_control yes

🐟 Setting Fish as the Default Shell

Archains uses Fish as its default shell for an enhanced command-line experience.

Run:

bash
chsh -s /usr/bin/fish


Log out and log back in for the changes to take effect.

⭐ Starship Prompt Configuration

Archains uses Starship for a customizable and visually appealing shell prompt.

Install Starship

Run the following command:

bash
curl -sS https://starship.rs/install.sh | sh


Follow the installation instructions provided by the installer.

🛠️ Technologies Used
Arch Linux – Base operating system
Hyprland – Dynamic Wayland compositor
Kitty – GPU-accelerated terminal emulator
Fish – Friendly interactive shell
Starship – Cross-shell customizable prompt
Neovim – Terminal-based text editor
📌 Credits

Archains is a customized Arch Linux environment built around Hyprland, with personalized configurations and tools to create a cohesive desktop experience.

Made with ❤️ for the Arch Linux community.
