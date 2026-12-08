# ==============================
# Development Tools
# ==============================
# 注：NVM 已在 ~/.zshrc 中通过 Oh My Zsh 的 nvm 插件以懒加载方式启用

# Pyenv
if [[ -d "$HOME/.pyenv" ]]; then
    export PYENV_ROOT="$HOME/.pyenv"
    path=("$PYENV_ROOT/bin" $path)
    if (( $+commands[pyenv] )); then
        eval "$(pyenv init -)"
        eval "$(pyenv virtualenv-init -)"
    fi
fi
