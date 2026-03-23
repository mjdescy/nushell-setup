brew remove atuin fd fresh-editor tere yazi zoxide

let $autorun_dir = ($nu.user-autoload-dirs | first)

rm "$autorun_dir/*.nu"

config reset --without-backup
