# This script configures nushell the way I like it.
# It is intended to be run once, and it will copy the configuration files
# to the appropriate locations.

# Test if a command exists
def command-exists [
    $cmd
] {
    (which $cmd | get command | length) > 0
}

def get-user-autoload-dir [] {
    $nu.user-autoload-dirs | first
}

# Copy a file to the user's autoload directory
def copy-to-user-autoload-dir [
    $path
] {
    let $user_autoload_dir = (get-user-autoload-dir)

    # Create the user autoload directory if it doesn't exist
    # Note: `mkdir` will not throw an error if the directory already exists,
    # so we can safely call it before checking if the directory exists.
    mkdir "$user_autoload_dir"

    cp "$path" "$user_autoload_dir"
}

def configure-nushell [] {
    # Adjust the configuration settings in config.nu
    edit-nu-config

    # Install and configure additional tools and their Nushell integrations
    install-and-configure-atuin
    install-and-configure-fresh-editor
    install-and-configure-starship
    install-and-configure-tere
    install-and-configure-zoxide

    echo "Nushell has been configured successfully! Restart Nushell to see the changes."
}

def edit-nu-config [] {
    let prepend_lines = [
        'use std/util "path add"'
        ""
    ]

    let append_lines = [
        ""
        "# Adjust path"
        'path add /home/linuxbrew/.linuxbrew/bin'
        ""
        "# Don't show the banner when starting Nushell"
        "set-env config.show_banner false"
        ""
        "# Store history in a sqlite database"
        'set-env config.history.file_format sqlite'
        ""
        "# Always move deleted files to the trash instead of permanently deleting them"
        "set-env config.rm.always_trash true"
    ]

    # Prepend and append the lines to the config.nu file
    open $nu.config-path | lines | prepend $prepend_lines | append $append_lines | save $nu.config-path
}

# Install and configure atuin
def install-and-configure-atuin [] {
    print "Installing atuin..."
    brew install atuin

    if (not (command-exists "atuin")) {
        error make { msg: "Error: atuin is not installed. Please check the installation logs." }
    }

    const $src_config_file_path = (path self . | "autoload/atuin-disable-up-arrow.nu")
    let $dest_config_file_path = (get-user-autoload-dir) | path join "atuin-disable-up-arrow.nu"
    cp $src_config_file_path $dest_config_file_path

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: "Error: atuin nushell integration file was not created at $dest_config_file_path." }
    }
}

# Install and configure fresh editor
def install-and-configure-fresh-editor [] {
    print "Installing fresh editor..."
    brew install fresh-editor

    if (not (command-exists "fresh")) {
        error make { msg: "Error: fresh is not installed. Please check the installation logs." }
    }

    # Set the default editor in config.nu
    let editor_env_lines = [
        ""
        "# Set the default editor"
        "set-env buffer_editor fresh"
        "set-env VISUAL fresh"
        "set-env EDITOR fresh"
    ]

    open $nu.config-path | lines | append $editor_env_lines | save $nu.config-path
}

# Install and configure starship prompt
def install-and-configure-starship [] {
    print "Installing starship..."
    brew install starship

    if (not (command-exists "starship")) {
        error make { msg: "Error: starship is not installed. Please check the installation logs." }
    }

    let $config_file_path = (get-user-autoload-dir) | path join "starship.nu"

    starship init nu | save -f $config_file_path

    if (not ($config_file_path | path exists)) {
        error make { msg: "Error: starship configuration file was not created at $config_file_path." }
    }
}

# Install and configure tere
def install-and-configure-tere [] {
    print "Installing tere..."

    brew install tere

    if (not (command-exists "tere")) {
        error make { msg: "Error: tere is not installed. Please check the installation logs." }
    }

    const $src_config_file_path = (path self . | "autoload/tere.nu")
    let $dest_config_file_path = (get-user-autoload-dir) | path join "tere.nu"
    cp $src_config_file_path $dest_config_file_path

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: "Error: tere nushell integration file was not created at $dest_config_file_path." }
    }
}

# Install and configure zoxide
def install-and-configure-zoxide [] {
    print "Installing zoxide..."
    brew install zoxide

    if (not (command-exists "zoxide")) {
        error make { msg: "Error: zoxide is not installed. Please check the installation logs." }
    }

    let $dest_config_file_path = (get-user-autoload-dir) | path join "zoxide.nu"
    zoxide init nushell | save -f $dest_config_file_path

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: "Error: zoxide nushell integration file was not created at $dest_config_file_path." }
    }
}