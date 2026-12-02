# 个人开发环境配置

软件装好后，用 GNU Stow 将仓库里的配置链接到当前用户的家目录。每个应用在 `app/` 下有一个同名目录，包内路径就是配置在家目录里的位置。

## 快速开始

准备好 GNU Stow 和需要配置的应用。从仓库根目录进入 `app/`，按需选择包名：

```sh
cd app
ls -d */                         # 查看可用配置
stow -nv -t "$HOME" zellij       # 预览将创建的链接
stow -t "$HOME" zellij           # 应用 Zellij 配置
```

打开 Zellij 的新会话即可使用配置。可以用 `readlink -f ~/.config/zellij/config.kdl` 检查实际指向的文件。请把仓库放在长期保留的位置，软链接需要访问这里的源文件。

以下命令也在 `app/` 下运行。该目录中的 `.stowrc` 让 Stow 逐文件建链，应用自行生成的其他文件留在家目录。

```sh
stow -t "$HOME" nvim tmux        # 一次应用多个包
stow -t "$HOME" */               # 应用所有包
stow -D -t "$HOME" zellij        # 撤销 Zellij 的链接，仓库里的配置仍然保留
```

## 已有配置或旧版链接

如果预览报告冲突，先用 `ls -ld` 检查提示中的目标路径。例如旧脚本可能把整个 `~/.config/zellij` 链接到了旧仓库。确认旧链接的去向，或比较并备份已有的普通文件，再将冲突项移到备用位置，重新预览并应用。要恢复原配置，先用 `stow -D` 撤销对应包，再把备份移回原位。

## 日常维护

- **改配置**。编辑仓库里的文件，或通过家目录里的软链接编辑。用 `git diff` 查看修改，再按应用自身的方式重载配置。
- **加配置**。例如要管理 `~/.config/kitty/kitty.conf`，就把文件放进 `app/kitty/.config/kitty/kitty.conf`。从 `app/` 执行 `stow -t "$HOME" kitty` 即可。新增应用遵循相同目录规则。
- **已有包新增或移除了文件**。更新仓库后，在 `app/` 运行 `stow -R -t "$HOME" 包名` 刷新链接。

## 配置范围

终端和编辑器配置包括 Zsh、tmux、Zellij、Alacritty、Kitty、Vim、Neovim 和 Helix。其余包包括 SQLite、Shell 函数和片段、IBus Rime 用户配置及 GNOME 桌面启动项。Zsh 配置沿用已有的 Oh My Zsh 和插件，GNOME 启动项的程序路径见对应的 `.desktop` 文件。

Zellij 使用 `Alt+1` 到 `Alt+5` 切换标签页。在搜索或重命名时，这组按键留给文本输入。

Windows Terminal 配置保存在 `window-terminal.json`。WSL 系统模板、开发工具安装脚本及编辑器镜像见 [Linux 仓库](https://github.com/pi12138/Linux)。
