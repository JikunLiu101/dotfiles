# dotfiles

我的终端配置。换电脑时从这里恢复，保证每台机器的 zsh 一样。

## 有什么

```
zsh/zshrc               通用的 zsh 配置，装成 ~/.zshrc（软链接）
zsh/zshrc.local.example 本机配置的模板
Brewfile                zsh 配置用到的工具
install.sh              在新电脑上装好以上内容
```

zsh 配置提供：

- 两行提示符：用户名、路径、git 分支和改动状态、kube context、AWS profile；第二行的 `%` 在上一条命令失败时变红。
- kube context 和 AWS profile 名字里带 prod 或 external 显示红色，带 uat 显示黄色，其他显示绿色。
- 右侧显示时间，命令超过 3 秒时显示耗时。
- 输入时语法高亮，自动补全建议显示为暗灰色。
- `ll`、`la`、`lt` 用 eza，`cat` 和 `man` 用 bat，`git diff` 用 delta。
- jenv 按需加载，开终端更快。

## 两层

- **仓库里只放通用配置。** 不放公司信息、内部域名、账号、证书路径。
- **本机和公司专用的放 `~/.zshrc.local`**，不进 git。`~/.zshrc` 会自动加载它。比如：额外的 PATH、公司的 TLS 证书、云 SDK、`ZSH_KUBE_CTX_STRIP`（提示符里去掉 kube context 名字的公共前缀）。

## 新电脑

```bash
git clone <仓库地址> ~/Personal/dotfiles && cd ~/Personal/dotfiles
./install.sh            # 先看会改什么
./install.sh --apply    # 再执行
```

然后编辑 `~/.zshrc.local`，新开一个终端。

`install.sh` 会：

1. 把已有的 `~/.zshrc` 改名备份，再把 `~/.zshrc` 链接到 `zsh/zshrc`。
2. 没有 `~/.zshrc.local` 时从模板复制一份。
3. 用 Homebrew 装 `Brewfile` 里的工具。
4. 在全局 git 配置里设置用 delta 显示 diff。

## 注意

- `~/.zshrc` 是软链接，改它就是改仓库里的文件，改完记得提交。
- 有些安装程序（OpenSpec、pipx、gcloud 等）会往 `~/.zshrc` 末尾追加内容。追加后要判断：通用的留在 `zsh/zshrc` 里提交，本机专用的挪到 `~/.zshrc.local`。
