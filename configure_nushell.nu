# This script configures nushell the way I like it.
# It is intended to be run once, and it will copy the configuration files
# to the appropriate locations.

# Utility functions ##########################################################

# Wrap the brew install command to check if the installation was successful
def brew-install [
    $package
    $command = ""
] {
    let command_name = if $command == "" { $package } else { $command }

    print $"Installing ($package)..."
    brew install $package

    print $"Checking if ($command_name) is installed..."
    if (not (command-exists $command_name)) {
        error make { msg: $"Error: ($package) is not installed. Please check the installation logs." }
    }
}

# Test if a command exists
def command-exists [
    $cmd
] {
    (which $cmd | get command | length) > 0
}

# Check if a file contains a specific string
def file-contains [file: string, needle: string] {
    open $file | str contains $needle
}

def get-user-autoload-dir [] {
    $nu.user-autoload-dirs | first
}

# Copy a file to the user's autoload directory and return the destination path
def copy-to-user-autoload-dir [
    $path
] {
    let user_autoload_dir = (get-user-autoload-dir)

    # Create the user autoload directory if it doesn't exist
    # Note: `mkdir` will not throw an error if the directory already exists,
    # so we can safely call it before checking if the directory exists.
    mkdir $user_autoload_dir

    print $"Copying ($path) to ($user_autoload_dir)..."
    let dest_path = ($user_autoload_dir | path join ($path | path basename))
    cp $path $dest_path

    return $dest_path 
}

# Tool install and configuration functions####################################

def edit-nu-config [] {
    if not (file-contains $nu.config-path 'use std/util "path add"') {
        let prepend_lines = [
            'use std/util "path add"'
            ""
        ]
        open $nu.config-path | lines | prepend $prepend_lines | save --force $nu.config-path
    }

    if not (file-contains $nu.config-path 'path add /home/linuxbrew/.linuxbrew/bin') {
        let append_lines = [
            ""
            "# Adjust path"
            'path add /home/linuxbrew/.linuxbrew/bin'
            ""
            "# Don't show the banner when starting Nushell"
            "$env.config.show_banner = false"
            ""
            "# Store history in a sqlite database"
            '$env.config.history.file_format = "sqlite"'
            ""
            "# Always move deleted files to the trash instead of permanently deleting them"
            "$env.config.rm.always_trash = true"
        ]
        open $nu.config-path | lines | append $append_lines | save --force $nu.config-path
    }
}

# Install and configure atuin
def install-and-configure-atuin [] {
    brew-install "atuin"

    const src_config_file_path = ((path self .) | path join "autoload" "atuin-disable-up-arrow.nu")
    let dest_config_file_path = (copy-to-user-autoload-dir $src_config_file_path)

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: $"Error: atuin nushell integration file was not created at ($dest_config_file_path)." }
    }
}

# Install and configure fd
def install-and-configure-fd [] {
    brew-install "fd"
}

# Install and configure fresh editor
def install-and-configure-fresh-editor [] {
    brew-install "fresh-editor" "fresh"

    if not (file-contains $nu.env-path '$env.VISUAL = "fresh"') {
        let editor_env_lines = [
            ""
            "# Set the default editor"
            '$env.VISUAL = "fresh"'
            '$env.EDITOR = "fresh"'
        ]
        open $nu.env-path | lines | append $editor_env_lines | save --force $nu.env-path
    }

    if not (file-contains $nu.config-path '$env.config.buffer_editor = "fresh"') {
        let editor_config_lines = [
            ""
            "# Set the default editor"
            '$env.config.buffer_editor = "fresh"'
        ]
        open $nu.config-path | lines | append $editor_config_lines | save --force $nu.config-path
    }
}

# Install and configure starship prompt
def install-and-configure-starship [] {
    brew-install "starship"

    let config_file_path = ((get-user-autoload-dir) | path join "starship.nu")
    starship init nu | save --force $config_file_path

    if (not ($config_file_path | path exists)) {
        error make { msg: $"Error: starship configuration file was not created at ($config_file_path)." }
    }

    const src_config_file_path = ((path self .) | path join "config" "starship.toml")
    let dest_config_file_path = ($env.HOME | path join ".config" "starship.toml")
    cp $src_config_file_path $dest_config_file_path
}

# Install and configure tere
def install-and-configure-tere [] {
    brew-install "tere"

    const src_config_file_path = ((path self .) | path join "autoload" "tere.nu")
    let dest_config_file_path = (copy-to-user-autoload-dir $src_config_file_path)

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: $"Error: tere nushell integration file was not created at ($dest_config_file_path)." }
    }
}

# Install and configure yazi
def install-and-configure-yazi [] {
    brew-install "yazi"

    const src_config_file_path = ((path self .) | path join "autoload" "yazi.nu")
    let dest_config_file_path = (copy-to-user-autoload-dir $src_config_file_path)

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: $"Error: yazi nushell integration file was not created at ($dest_config_file_path)." }
    }
}

# Install and configure zoxide
def install-and-configure-zoxide [] {
    brew-install "zoxide"

    let dest_config_file_path = ((get-user-autoload-dir) | path join "zoxide.nu")
    zoxide init nushell | save --force $dest_config_file_path

    if (not ($dest_config_file_path | path exists)) {
        error make { msg: $"Error: zoxide nushell integration file was not created at ($dest_config_file_path)." }
    }
}

# Main function ##############################################################

def main [] {
    # Adjust the configuration settings in config.nu
    edit-nu-config

    # Install and configure additional tools and their Nushell integrations
    install-and-configure-atuin
    install-and-configure-fd
    install-and-configure-fresh-editor
    install-and-configure-starship
    install-and-configure-tere
    install-and-configure-yazi
    install-and-configure-zoxide

    echo "Nushell has been configured successfully! Restart Nushell to see the changes."
}

# Execute main function ######################################################

main