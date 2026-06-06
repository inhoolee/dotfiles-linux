set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_CACHE_HOME $HOME/.cache
set -gx XDG_DATA_HOME $HOME/.local/share
set -gx XDG_STATE_HOME $HOME/.local/state

set -gx PYTHONDONTWRITEBYTECODE 1
set -gx PYTHONUNBUFFERED 1
set -gx PIP_REQUIRE_VIRTUALENV false

if test -d $HOME/.local/share/man
    set -gx MANPATH $HOME/.local/share/man $MANPATH
end
