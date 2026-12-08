# ==============================
# Aliases
# ==============================

# Common shortcuts
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'

# 回收站安全删除（仅在已安装 trash-cli 时替换 rm，避免未安装环境 rm 不可用）
if (( $+commands[trash-put] )); then
    alias rm='trash-put'
    alias rmbin='/usr/bin/rm'
fi
