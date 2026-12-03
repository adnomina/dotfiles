function changelog --description 'List feat commits on the branch as Markdown and copy to clipboard'
    if not git rev-parse --is-inside-work-tree >/dev/null 2>&1
        echo "Error: not a git repository." >&2
        return 1
    end

    set -l branch (git rev-parse --abbrev-ref HEAD)

    # Base branch: argument, else origin/HEAD, else main/master
    set -l base $argv[1]
    if test -z "$base"
        set base (git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
    end
    if test -z "$base"
        for candidate in main master
            if git show-ref --verify --quiet refs/heads/$candidate
                set base $candidate
                break
            end
        end
    end
    if test -z "$base"
        echo "Error: no base branch found. Usage: changelog <base>" >&2
        return 1
    end

    set -l fork (git merge-base $base HEAD)
    or begin
        echo "Error: no common ancestor with $base." >&2
        return 1
    end

    # Keep feat, feat(scope), feat!, and feat(scope)! subjects; remove the prefix
    set -l commits (git log --no-merges --reverse --format='%s (%h)' $fork..HEAD \
        | string replace --filter --regex '^feat(\([^)]*\))?!?:\s*' '- ')
    if test (count $commits) -eq 0
        echo "No feat changes on '$branch' relative to '$base'." >&2
        return 0
    end

    set -l output "## Changes in `$branch`" "" $commits

    printf '%s\n' $output

    set -l clip
    if type -q pbcopy
        set clip pbcopy
    else if type -q wl-copy
        set clip wl-copy
    else if type -q xclip
        set clip xclip -selection clipboard
    end

    if test -n "$clip"
        printf '%s\n' $output | $clip
        echo "✔ Copied "(count $commits)" feat change(s) to the clipboard." >&2
    else
        echo "Warning: no clipboard tool found." >&2
    end
end
