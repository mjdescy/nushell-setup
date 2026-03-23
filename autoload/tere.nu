# launch tere, then change directory on exit
def --env cdd [] {
    let result = (^tere)
    if $result != "" { cd $result }
}
