if command -q eza
    alias ls "eza --icons=auto --group-directories-first"
    alias ll "eza -lah --icons=auto --group-directories-first --git"
    alias tree "eza --tree --icons=auto"
else
    alias ll "ls -lah"
end

if command -q bat
    alias catp "bat --paging=never"
else if command -q batcat
    alias bat batcat
    alias catp "batcat --paging=never"
end

if command -q fd
    alias fdf "fd --hidden --exclude .git"
else if command -q fdfind
    alias fd "fdfind"
    alias fdf "fdfind --hidden --exclude .git"
end

if command -q rg
    alias rga "rg --hidden --glob '!.git'"
end

if command -q btop
    alias top btop
else if command -q htop
    alias top htop
end

alias gst "git status --short"
alias gl "git log --oneline --decorate --graph -20"
alias gp "git pull --ff-only"
