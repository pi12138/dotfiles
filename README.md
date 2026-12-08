# 个人开发环境配置

使用 GNU Stow 将仓库里的配置软链接到当前用户的家目录（`$HOME`）。每个应用在 `app/` 下对应一个同名目录，包内相对路径即配置在家目录中的目标位置。

仓库根目录的 `.stowrc` 已统一配置默认参数：

```text
--dir=app
--target=~
--no-folding
--verbose=1
--ignore \.DS_Store$
--ignore \.sw[a-p]$
--ignore (^|/)README\.md$
```

> **重要**：GNU Stow 只读取 `~/.stowrc` 和**当前工作目录**的 `.stowrc`。以下所有 `stow` 命令都请在**仓库根目录**直接执行，不需要 `cd app`，也不需要手动传 `-t "$HOME"`。
>
> - 建议使用 GNU Stow 2.3+（原生支持在 `.stowrc` 中展开 `~`）。
> - 请将仓库克隆并保存在长期固定的路径下，家目录中的软链接会直接指向这里的源文件。

---

## 快速开始

在仓库根目录执行以下命令：

```sh
# 1. 查看所有可用包
ls -1 app

# 2. 应用单个包（建议先 -n 预览再正式执行）
stow -n zellij              # 预览将创建的链接，不做实际改动
stow zellij                 # 应用 Zellij 配置

# 3. 一次应用多个包
stow nvim tmux zellij

# 4. 一次应用全部包
stow $(ls app)

# 5. 验证软链接是否生效
readlink -f ~/.config/zellij/config.kdl
```

撤销（删除）软链接，仓库里的源文件会完整保留：

```sh
stow -D zellij              # 撤销单个包
stow -D nvim tmux           # 撤销多个包
stow -n -D zellij           # 先预览撤销操作
```

如某次执行不需要详细日志输出，可临时覆盖详细级别：`stow --verbose=0 zellij`。

---

## 关于 `--no-folding` 的说明与权衡

本项目在 `.stowrc` 中全局开启了 `--no-folding`（逐文件建链，不折叠目录）。这样 `rime`（会自动生成词库与 `build/`）、`nvim`（会生成 `lazy-lock.json`）、`gnome-applications`（共享 `~/.local/share/applications`）等应用写入的本地文件不会污染 Git 仓库。

开启 `--no-folding` 后，需要了解它与默认折叠模式的操作差异：

| 场景 | 默认（折叠目录） | `--no-folding`（当前配置） |
| :--- | :--- | :--- |
| 软件在配置目录自动生成新文件 | 直接写入 Git 仓库，污染工作区 | 留在本地真实目录，仓库保持干净 |
| 在 Git 仓库里**新建**配置文件 | 立即生效（整个目录是软链接） | 不会自动出现，需补跑 `stow -R <pkg>` 创建新链接 |
| 在 Git 仓库里**删除/重命名单个文件** | 立即生效，无残留 | 本地留下悬空软链接，需补跑 `stow -R <pkg>` 清理 |
| 在 Git 仓库里**删除整个子目录** | 立即生效，无残留 | 删除后再跑 `stow -R` **无法**清理已消失子目录里的旧链，建议删除前先 `stow -D <pkg>` |

---

## 日常维护全场景

以下命令均在**仓库根目录**执行。

### 1. 修改已有配置文件的内容

直接编辑仓库里的文件，或通过家目录里的软链接编辑（两者指向同一份文件），**无需重新运行 `stow`**。改完后用 `git diff` 检查变更，并按各应用自身方式重载配置。

### 2. 已有包中新增了文件

例如在 `app/nvim/.config/nvim/lua/plugins/` 下新增了一个插件配置文件：

```sh
stow -n -R nvim             # 可选：先预览
stow -R nvim                # 刷新软链接，让新文件生效
```

### 3. 已有包中删除或重命名了单个文件

修改或删除仓库里的文件后，对对应包执行一次 restow 即可清理旧的悬空软链接并补建新链接：

```sh
stow -R nvim
```

### 4. 已有包中删除整个子目录或大规模重构

当整个子目录被删除后，Stow 在 `stow -R` 时不会再进入已不存在的子目录，可能导致目标目录残留悬空软链接。推荐流程为**先卸后改再装**：

```sh
stow -D nvim                # 1. 删除/重构前先撤销旧链接
# ... 在 app/nvim 下删除子目录或重命名目录 ...
stow nvim                   # 2. 改完后重新建链
```

### 5. 新增一个应用包

按目标路径在 `app/<包名>/` 下建好目录和文件。例如要管理 `~/.config/foo/config.toml`，就把文件放到 `app/foo/.config/foo/config.toml`，然后：

```sh
stow -n foo                 # 预览
stow foo                    # 应用
```

### 6. 在另一台机器 `git pull` 拉取更新后同步

如果只改了文件内容，拉取后即刻生效；如果本次拉取包含**新增、删除或重命名文件**，需要刷新对应包的链接：

```sh
# 只刷新已知变动的包
stow -R nvim zsh

# 或者全量刷新（建议先 -n 预览）
stow -n -R $(ls app)
stow -R $(ls app)
```

### 7. 排查与清理残留的悬空软链接

如果忘记在删目录前跑 `stow -D`，可以用 `find` 检查常见配置目录下是否有指向失效路径的悬空软链接：

```sh
find ~/.config ~/.local/share/applications -maxdepth 4 -xtype l 2>/dev/null
```

确认列出的死链确实属于本仓库且不再需要后，再手动 `rm` 清理。

### 8. 仅限本机的私有配置（不入库）

得益于 `--no-folding`，家目录下的配置目录都是真实目录。如果某台机器需要额外的私有或临时配置文件，可以直接放进本机对应的配置目录（只要不与仓库内已有文件重名），不会影响 `git status`。例如 Zsh 会在启动最后自动加载本机的 `~/.config/zsh/local.zsh`（不入库），适合存放 `PROXY_ADDR`、Token 或机器专属覆盖配置。

---

## 已有配置或旧版链接冲突处理

如果 `stow -n <pkg>` 提示冲突（例如 `cannot stow ... over existing target`），说明家目录里已经存在同名普通文件，或指向其他路径的旧软链接：

1. 用 `ls -ld <冲突路径>` 确认它是指向旧仓库的软链接，还是本机已有普通文件。
2. 如为普通文件，先与仓库版本对比，按需备份后移走（例如 `mv ~/.zshrc ~/.zshrc.bak`）；如为废弃的旧软链接，直接删除。
3. 重新执行 `stow -n <pkg>` 确认无冲突后，执行 `stow <pkg>`。
4. 如需回退到原配置，先 `stow -D <pkg>` 撤销软链接，再把备份文件移回原位。

> 注意：GNU Stow 虽然提供 `--adopt` 参数，但它会直接用本地已有文件**覆盖**仓库里的文件，日常不建议盲目使用。如不慎使用，可通过 `git diff` 检查改动并用 `git checkout -- .` 恢复。

---

## 配置范围

- **终端与编辑器**：`zsh`（含 `.zshrc` 与 `~/.config/zsh/` 模块化配置）、`tmux`、`zellij`、`alacritty`、`kitty`、`vim`、`nvim`、`helix`
- **其他工具与桌面**：`sqlite`、`rime`（IBus Rime 用户配置）、`gnome-applications`（GNOME 桌面启动项）

补充说明：

- Zsh 配置沿用已有的 Oh My Zsh 和插件；GNOME 启动项的程序路径见 `app/gnome-applications` 中对应的 `.desktop` 文件。
- Zellij 使用 `Alt+1` 到 `Alt+5` 切换标签页；在搜索或重命名时，这组按键留给文本输入。
- Windows Terminal 配置保存在 `window-terminal.json`。WSL 系统模板、开发工具安装脚本及编辑器镜像见 [Linux 仓库](https://github.com/pi12138/Linux)。
