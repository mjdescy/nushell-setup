use std/util "path add"

# config.nu
#
# Installed by:
# version = "0.111.0"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings, 
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

# Adjust path
path add /home/linuxbrew/.linuxbrew/bin

# Don't show the banner when starting Nushell
$env.config.show_banner = false

# Set the default editor
$env.config.buffer_editor = "fresh"
$env.config.VISUAL = "fresh"
$env.config.EDITOR = "fresh"

# Store history in a sqlite database
$env.config.history.file_format = "sqlite"

# Always move deleted files to the trash instead of permanently deleting them
$env.config.rm.always_trash = true
