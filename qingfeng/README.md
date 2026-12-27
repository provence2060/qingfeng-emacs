# Qingfeng Emacs · 清风 Emacs · 第一次用，从一道例题开始

这是 [Qingfeng Emacs 1.1](../README.md) 的操作指南。使用 Emacs 30 自带的功能；启动时不下载包、不联系 AI。

## 五分钟试用

1. 新开 GNU Emacs。已经打开的窗口不用关，也不会被强制改动。按 `C-c q ?` 回首页。`C-c q e` 表示先按 Ctrl+c，松开，再依次按 q 和 e。
2. 按 `C-c q e`，打开一份新的中文特征值例题副本。光标已停在可输入的位置。直接按 `C-c q b`，看清命令，按提示确认。等到底部出现 `Compilation finished`，回源稿按 `C-c q p`，让系统 PDF 阅读器打开预览。切换缓冲区可用 `C-x b`。
3. 在示例注释下的空行单独输入 `lx`，按 Tab。填入「若两个对角元都增加 1，特征向量怎样变化？」按 `C-c q n` 跳到解答，写「两个特征值都增加 1，原特征向量仍适用。」按 `C-x C-s` 保存，重新编译。`lt` 是例题，`zt` 是真题。三个环境和 `solution` 需由文档定义，例稿已备好。
4. 在数学环境内按 `C-c q m`，输入 `2 1; 1 2`，得到 `bmatrix`。也能选中规则的数字表格后按同样的键。空格分列，换行或分号分行；含空格的复杂表达式请直接编辑 LaTeX。使用 `amsmath`。
5. 需要作为正式稿时，先用 `C-x C-w` 另存到自己的项目。练习稿在用户缓存中，预览 PDF 和辅助文件在 `~/.emacs.d/qingfeng/tex/`，不是发布件。主稿改名后需重新编译。学校或教学项目有专用流程时，按项目流程发布。

## 常用键

在 `C-c q` 后稍等看提示。`C-g` 取消；`C-h k` 后按快捷键看帮助。

| 末键 | 用途 |
| --- | --- |
| `?` / `d` / `e` | 工作台 / 同一工作台 / 新的例题副本 |
| `t` / `n` / `m` | 选旧教学模板 / 跳至刚插入的解答 / 填矩阵 |
| `b` / `p` | 已保存的 `.tex` 主稿用 `latexmk -xelatex` 构建 / 打开预览 |
| `i` / `v` | RefTeX 插入引用 / 查看光标所在交叉引用；需文档自身的标签、文献库。`C-c (` 插入标签，`C-c )` 插入引用。 |
| `l` / `k` | 在引用键上打开同名 PDF / Markdown 笔记。未配置目录时临时选择，不建文件。 |
| `j` | 跳到最近编译或搜索的下一处结果（`next-error`）；加前缀 `C-u` 从头开始。 |
| `f` / `g` / `s` | 在项目找文件 / 搜正文 / 查看版本状态 |
| `r` | 确认后经 `~/MathLab/lab` 运行已保存的 `.py`、`.R`、`.jl`；Python 用 core，R 用 stats-r，Julia 用工作台项目。不要运行来历不明的文件。 |
| `o` | 从 `qf-vault` 选择已有笔记。可在 `qf-home-links` 设置首页快捷入口；修改 Markdown 会改变同一原文件。 |
| `a` | 输入目标，按当前模式生成本地提问草稿；有活动选区才带选段。草稿不是 AI 回答，不读取全文、不自动复制或发送。核查后再决定交给谁。 |

`C-x C-f` 打开，`C-x C-s` 保存，`C-x C-c` 退出。普通 `.md` 用文本模式，Python 用内置模式，R 和 Julia 有基础注释、高亮与运行入口，不包含 ESS、Julia LSP 或调试器。此次用原生 LaTeX + RefTeX，不要求安装 AUCTeX。`-norc` 避开个人或工程 latexmk 启动脚本，不适用于依赖定制构建链的项目。只编译可信文件。

## 启动和维护

- 普通入口 `emacs`。想重复打开文件快一些，先从终端运行 `qemacs`，保留窗口，再从另一终端运行 `qemacs 文件名`。它只在首次主动启动时开名为 `qingfeng` 的本地 Emacs server。关闭该进程后停止，没有后台开机服务。独立的普通 `emacs` 窗口不参与复用。
- 旧版基准见[上游提交](https://github.com/provence2060/.emacs.d/commit/a45f86bbff5ea703351bfc0891eaa8c695a92e11)。新入口只按需加载 `qf-*.el`，从 `../snippets/latex-mode/` 直接读 `liti`、`lianxi`、`zhenti` 三个文本，不执行旧 Lisp。主题语来自 2022 年 `init-dashboard.el`。请保留整个目录关系。
- macOS：预设 MacTeX 和 Homebrew 常用路径，使用 `open`。Mac 还需本机 Emacs、TeX 与独立可用的计算入口，不能复制 Linux 二进制。尚未在 Mac 实机测试。
- 私有调整放 `~/.emacs.d/init-local.el`，例如 `(setq qf-vault (expand-file-name "~/Notes/"))`。`qf-lab` 可改为同接口的本机可执行文件。不要把密钥写入配置。`M-x customize` 的修改另存 `custom.el`。
- 回退：临时用 `emacs -Q`。长期停用先 `ls -l ~/.emacs.d/init.el ~/.local/bin/qemacs`，确认它们是指向本目录的链接，分别改名为未占用的 `init.el.disabled` 和 `qemacs.disabled`，再重开。不要删除 `.emacs.d`、仓库或原始下载。恢复时把链接名改回即可。

离线自测（从本目录执行，测试缓存使用单独的临时目录）：

```sh
emacs -Q --batch --eval '(setq user-emacs-directory (file-name-as-directory (make-temp-file "qf-test-" t)))' -l ./init.el -l ./qf-tests.el -f ert-run-tests-batch-and-exit
```
