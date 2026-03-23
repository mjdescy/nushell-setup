let autorun_dir = ($nu.user-autoload-dirs | first)

config reset --without-backup

rm $"($autorun_dir)/*.nu"
