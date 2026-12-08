# ==============================
# Environment & PATH
# ==============================

# 自动去重 PATH
typeset -U path PATH

# Go 语言环境（仅当本地自定义 Go 目录存在时设置 GOROOT，避免干扰系统 Go）
export GOPATH="$HOME/.go"
if [[ -d "$HOME/.local/go/bin" ]]; then
    export GOROOT="$HOME/.local/go"
    path=("$GOROOT/bin" $path)
fi

# 用户本地可执行目录（~/.local/bin 置前以优先于系统旧版工具）
[[ -d "$HOME/.local/bin" ]] || mkdir -p "$HOME/.local/bin"
path=("$HOME/.local/bin" $path "$GOPATH/bin")

export PATH
