# ==============================
# Proxy Management Functions
# ==============================

# Enable terminal proxy
# 可在 ~/.config/zsh/local.zsh 中预设 PROXY_ADDR 和 PROXY_PORT
proxy_on() {
    local addr="${1:-$PROXY_ADDR}"
    local port="${2:-${PROXY_PORT:-7890}}"

    if [[ -z "$addr" ]]; then
        echo "❌ 未指定代理地址"
        return 1
    fi

    local proxy="http://${addr}:${port}"
    export http_proxy="$proxy"
    export https_proxy="$proxy"
    export all_proxy="$proxy"
    export ws_proxy="$proxy"
    export wss_proxy="$proxy"
    export HTTP_PROXY="$proxy"
    export HTTPS_PROXY="$proxy"
    export ALL_PROXY="$proxy"
    export WS_PROXY="$proxy"
    export WSS_PROXY="$proxy"
    echo "终端代理已开启：$proxy"
}

# Disable terminal proxy
proxy_off() {
    unset http_proxy https_proxy all_proxy ws_proxy wss_proxy
    unset HTTP_PROXY HTTPS_PROXY ALL_PROXY WS_PROXY WSS_PROXY
    echo "终端代理已关闭。"
}
