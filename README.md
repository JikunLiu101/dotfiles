# dotfiles

我的终端配置。换电脑时从这里恢复，保证每台机器的 zsh 一样。

## 有什么

```
zsh/zshrc               通用的 zsh 配置，装成 ~/.zshrc（软链接）；设置 oh-my-zsh 和插件
zsh/custom/             oh-my-zsh 没有的部分，以及对它默认值的覆盖（ZSH_CUSTOM 指向这里）
  aliases.zsh           自己的 alias
  options.zsh           覆盖 oh-my-zsh 的 shell 选项
  prompt.zsh            提示符
  tools.zsh             jenv、eza、bat、autosuggestions、iTerm2
zsh/zshrc.local.example 本机配置的模板
Brewfile                zsh 配置用到的工具
install.sh              在新电脑上装好以上内容
```

## oh-my-zsh

基础功能交给 [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh)：补全、history、git 和 kubectl 等 alias。仓库里只放 oh-my-zsh 没有的东西。

- 开启的插件：`git`、`kubectl`、`helm`、`terraform`、`aws`、`docker`、`gcloud`、`z`。`gcloud` 插件会在常见安装位置（比如 `~/google-cloud-sdk`）找 SDK，没装时什么都不做。git 和 kubectl 的 alias 用插件的写法，比如 `gco`、`gbD`、`kg`、`kcuc`。
- 不用 oh-my-zsh 主题（`ZSH_THEME=""`），提示符在 `zsh/custom/prompt.zsh`。
- 保留 oh-my-zsh 的 `share_history`：多个终端共享 history。
- 关掉 `auto_cd`（只输入目录名不会进入目录），也不让 oh-my-zsh 改终端标题。
- oh-my-zsh 自带的 lib 还会带来这些：`...` 表示 `../..`；cd 自动压栈，`-` 和 `1`–`9` 跳回之前的目录；`md`、`rd`、`l`、`lsa` 等 alias；`grep` 跳过 `.git`、`venv` 等目录；补全不区分大小写。
- oh-my-zsh 到时间会提醒更新，运行 `omz update` 更新。`sz` 用 `omz reload` 重新加载配置。
- 没装 oh-my-zsh 时，`~/.zshrc` 会提示并只加载 `zsh/custom/`。
- `zsh/custom/*.zsh` 在 oh-my-zsh 的插件之后按文件名顺序加载，所以这里的设置会覆盖插件的。

zsh 配置提供：

- 两行提示符：用户名、路径、git 分支和改动状态、Python venv、kube context 和 namespace、AWS profile、后台任务数；第二行的 `%` 在上一条命令失败时变红，并显示退出码，比如 `[127] %`。
- kube namespace 跟在 context 后面，比如 `uat/my-namespace`；namespace 是 default 或没设置时不显示。和 context 一样直接读 kubeconfig 文件，不调用 kubectl。
- 有后台或挂起的任务时显示任务数，避免忘了 Ctrl-Z 挂起的程序或还在跑的 port-forward。
- 通过 SSH 登录时，用户名后面显示主机名，比如 `user@host`。
- git 分支、Python venv、kube context、AWS profile、后台任务前面是各自的官方图标（git、Python、Kubernetes、AWS 的 logo，后台任务是齿轮），来自 [Nerd Fonts](https://www.nerdfonts.com/cheat-sheet)。
- 只在能显示这些图标的终端里用图标：Ghostty（自带）、iTerm2、VS Code、IntelliJ。后三个要装 `Brewfile` 里的 `font-symbols-only-nerd-font`，并把它设成备用字体：
  - iTerm2：Profiles → Text → Use a different font for non-ASCII text，选 Symbols Nerd Font Mono。
  - VS Code：`settings.json` 里 `"terminal.integrated.fontFamily": "Menlo, 'Symbols Nerd Font Mono', monospace"`。
  - IntelliJ：终端字体设置里的备用字体（fallback font）选 Symbols Nerd Font Mono。
- 其他终端（Claude 桌面端、macOS 自带 Terminal 等）改用文字标签：`git:main`、`py:.venv`、`k8s:uat/ns`、`aws:profile`、`jobs:1`，耗时显示成 `took 5s`。按 `TERM_PROGRAM` 和 `TERMINAL_EMULATOR` 判断终端。判断不准时，在 `~/.zshrc.local` 里设 `ZSH_PROMPT_NERD_FONT=1`（用图标）或 `0`（用文字）。
- 激活 venv 时显示 Python 图标和 venv 的名字，比如 `.venv`。离开 venv 所属的项目后，`.venv`、`venv` 这类通用名字前面会加上项目目录名，比如 `my-project/.venv`，忘了 deactivate 也能看出来。提示符上方不再多出一行 `(.venv)`。
- 第一行超过终端宽度时逐步缩短，直到放得下：路径中间的目录缩成首字母（`~/A/project`），去掉用户名（SSH 时保留），路径只留最后一级，截短分支名（`ci/pr-chec…`）。venv、kube、AWS、后台任务这些环境标记不会被截掉。改变窗口大小后，下一个提示符才会重新计算。
- kube context 和 AWS profile 名字里带 prod 或 external 显示红色，带 uat 显示黄色，其他显示绿色。
- 右侧显示时间。命令超过 3 秒时，在它的输出下面打一行暗色的耗时，前面是 Nerd Fonts 的计时器图标，比如 `<计时器图标> 5s`；没有图标的终端里是 `took 5s`。
- 输入时语法高亮，自动补全建议显示为暗灰色。
- `ll`、`la`、`lt` 用 eza，`cat` 和 `man` 用 bat，`git diff` 用 delta。
- jenv 按需加载，开终端更快。

## 两层

- **仓库里只放通用配置。** 不放公司信息、内部域名、账号、证书路径。
- **本机和公司专用的放 `~/.zshrc.local`**，不进 git。`~/.zshrc` 会自动加载它。比如：额外的 PATH、公司的 TLS 证书、云 SDK、`ZSH_KUBE_CTX_STRIP`（提示符里去掉 kube context 名字的公共前缀）。

## 新电脑

```bash
git clone https://github.com/JikunLiu101/dotfiles.git ~/Personal/dotfiles && cd ~/Personal/dotfiles
./install.sh            # 先看会改什么
./install.sh --apply    # 再执行
```

然后编辑 `~/.zshrc.local`，新开一个终端。要推送改动的话，再用 `gh auth login` 登录个人 GitHub 账号 JikunLiu101（公开仓库 clone 不需要登录）。

`install.sh` 会：

1. 没有 `~/.oh-my-zsh` 时 clone oh-my-zsh。不用它的官方安装脚本，因为那个脚本会替换 `~/.zshrc` 软链接。
2. 把已有的 `~/.zshrc` 改名备份，再把 `~/.zshrc` 链接到 `zsh/zshrc`。
3. 没有 `~/.zshrc.local` 时从模板复制一份。
4. 用 Homebrew 装 `Brewfile` 里的工具。
5. 在全局 git 配置里设置用 delta 显示 diff。
6. 让这个仓库固定用个人账号 JikunLiu101 推送和拉取，不管 gh 当前激活的是哪个账号（比如工作账号）。只改这个仓库的 `.git/config`：先清空全局的 credential helper，再加一个每次向 gh 要 JikunLiu101 token 的 helper。token 不会写到磁盘上。

## 注意

- `~/.zshrc` 是软链接，改它就是改仓库里的文件，改完记得提交。
- 有些安装程序（OpenSpec、pipx、gcloud 等）会往 `~/.zshrc` 末尾追加内容。追加后要判断：通用的挪到 `zsh/custom/` 里提交，本机专用的挪到 `~/.zshrc.local`。追加的内容在语法高亮那行之后，也要挪走。
