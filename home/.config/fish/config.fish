set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx PAGER less
set -gx LESS "-R"

for dir in $HOME/.local/bin $HOME/.cargo/bin $HOME/go/bin
    if test -d $dir
        fish_add_path -g $dir
    end
end

if status is-interactive
    set fish_greeting

    if command -q starship
        starship init fish | source
    end

    if command -q zoxide
        zoxide init fish | source
    end

    if command -q direnv
        direnv hook fish | source
    end
end
