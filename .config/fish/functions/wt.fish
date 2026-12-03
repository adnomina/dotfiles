function wt --description 'Search and pick Git worktrees to change into'
    set worktree (git worktree list | fzf)
    set path (string replace -r '\s+[0-9a-f]+\s+\[.*\]$' '' -- "$worktree")
    cd $path
end
