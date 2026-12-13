# Alias VI and VIM to NVIM
alias v2=nvim
alias vim=nvim
alias vi=nvim
alias oldvim="/usr/bin/vim"
# Allow vim bindings to zsh shell
bindkey -v
export PATH="$HOME/.bun/bin:$PATH"
source <(fzf --zsh)
alias f='vim $(fzf --style default --preview "fzf-preview.sh {}" --bind "focus:transform-header:file --brief {}")'

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Add fcd for faster finding of directories
fcd() {
    local dir
    dir=$(fd -t d 2>/dev/null |
      fzf --preview="ls -la {}" --bind "tab:down,btab:up")
    cd "$dir"
}

cheat() { clear && curl cheat.sh/"$1" ; }

# Add Go to ZSHRC
export GOBIN=$(go env GOPATH)/bin
export PATH=$GOBIN:$PATH

# Euporie Notebook ALIAS
alias ep='MPLBACKEND=Agg euporie-notebook --log-level=debug --log-file=euporie.log --graphics sixel'

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Guarded: a fresh machine has chruby (brew) before it has any built ruby, and
# an unguarded `chruby ruby-3.4.1` prints "unknown Ruby" on every shell start.
if [ -r /opt/homebrew/opt/chruby/share/chruby/chruby.sh ]; then
  source /opt/homebrew/opt/chruby/share/chruby/chruby.sh
  source /opt/homebrew/opt/chruby/share/chruby/auto.sh
  # run chruby to see actual version
  [ -d "$HOME/.rubies/ruby-3.4.1" ] && chruby ruby-3.4.1
fi

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH="$HOME/.local/bin:$PATH"

eval "$(mise activate zsh)"

# install.sh installs postgresql@14, but this line pinned @17, which was never
# installed - so it only ever added a dead PATH entry. Take the newest present.
for _pg in /opt/homebrew/opt/postgresql@17 /opt/homebrew/opt/postgresql@14; do
  [ -d "$_pg/bin" ] && export PATH="$_pg/bin:$PATH" && break
done
unset _pg

# /usr/local/bin/java (a managed-machine placeholder stub) sits
# ahead of the real Temurin JDK on PATH and no-ops instead of running, which
# silently breaks anything that just shells out to `java` (e.g. the Apex
# language server in nvim). Point JAVA_HOME at the real JDK so callers that
# honor it bypass the placeholder.
if [ -x /usr/libexec/java_home ]; then
  export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"
fi

# Add alias and function to print out my todo list.
todo_read() {
  local repo="$HOME/stone-zone/wiki"
  awk '
    $0 == "= Todos:" {flag=1}
    flag && /^_/ {print; exit}
    flag
  ' "$repo/content/todo.typ"
}

alias todo='todo_read'

export PATH="$HOME/.pyenv/bin:$PATH"
eval "$(pyenv init --path)"
eval "$(pyenv init -)"

cpprun() {
    g++ -x c++ -std=c++17 -O2 -Wall -Wextra -g "$1" -o /tmp/cpprun_out && /tmp/cpprun_out
}

javarun() {
    java --source 17 "$1" "${@:2}"
}


# Docker cleanup helpers
remove_all_docker_containers_and_volumes() {
    docker rm -vf $(docker ps -aq)
}

remove_all_docker_images() {
    echo "Removing all docker images."
    docker rmi -f $(docker images -aq)
}

nuke() {
    docker system prune -a --volumes -f
}

# Retry an rsync transfer until it succeeds
rsync_retry() {
    if [ "$#" -lt 2 ]; then
        echo "Usage: rsync_retry <source> <destination> [delay_seconds]" >&2
        return 2
    fi

    local source_path=$1
    local destination_path=$2
    local delay_seconds=${3:-10}
    local attempt=1

    while true; do
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] attempt ${attempt}: syncing ${source_path} -> ${destination_path}"

        rsync -avP --partial --append-verify \
            -e "ssh -o ServerAliveInterval=30 -o ServerAliveCountMax=6" \
            "$source_path" "$destination_path"
        local exit_code=$?

        if [ "$exit_code" -eq 0 ]; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] sync completed successfully"
            return 0
        fi

        echo "[$(date '+%Y-%m-%d %H:%M:%S')] rsync exited with code ${exit_code}; retrying in ${delay_seconds}s"
        attempt=$((attempt + 1))
        sleep "$delay_seconds"
    done
}

# Convert a PDF page to a JPEG. Usage: pdf2jpeg <input.pdf> [output.jpeg] [-p page_number]
pdf2jpeg() {
    local page=1
    local input=""
    local output=""

    while [ "$#" -gt 0 ]; do
        case "$1" in
            -p|--page)
                page="$2"
                shift 2
                ;;
            *)
                if [ -z "$input" ]; then
                    input="$1"
                else
                    output="$1"
                fi
                shift
                ;;
        esac
    done

    if [ -z "$input" ]; then
        echo "Usage: pdf2jpeg <input.pdf> [output.jpeg] [-p page_number]" >&2
        return 2
    fi

    if [ -z "$output" ]; then
        output="${input%.pdf}.jpeg"
    fi

    local page_index=$((page - 1))
    magick -density 300 "${input}[$page_index]" -quality 90 "$output"
}

# Machine/work-specific config (untracked; dotfiles repo is public)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

glow() { command glow -p -w "${COLUMNS:-80}" "$@"; }

# Throwaway nvim scratch buffer: work in a temp dir that is deleted on quit
scratch() {
    local dir
    dir=$(mktemp -d "${TMPDIR:-/tmp}/scratch.XXXXXX") || return 1
    # Quit commands (:q :wq :x ZZ) all force-quit and discard; nothing is ever saved
    (cd "$dir" && nvim scratch.txt \
        -c 'cnoreabbrev <expr> q getcmdtype()==":" && getcmdline()=="q" ? "q!" : "q"' \
        -c 'cnoreabbrev <expr> wq getcmdtype()==":" && getcmdline()=="wq" ? "q!" : "wq"' \
        -c 'cnoreabbrev <expr> x getcmdtype()==":" && getcmdline()=="x" ? "q!" : "x"' \
        -c 'nnoremap ZZ <Cmd>qa!<CR>')
    rm -rf "$dir"
}
