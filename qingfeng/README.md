# Qingfeng Emacs · 清风 Emacs · 第一次用，从一道例题开始

这是 [Qingfeng Emacs 1.4](../README.md) 的操作指南。使用 Emacs 30 自带的功能；启动时不下载包、不联系 AI。

## 用《残差与误差》试写一段论文

以下 `P I T X` 均为大写。先按 `C-c q P`，在独立缓存目录得到 [paper.tex](paper.tex) 和 [references.bib](references.bib) 的副本。原样编译需 XeLaTeX、latexmk、BibTeX、ctex、amsmath 和 amsthm。光标停在文末的练习空行。

1. **查文献**：输入「另见文献~」，按 `C-c q I`，选同目录的 `references.bib`。输入 `1997`，回车选择 Trefethen 和 Bau 的书，再回车插入 `\cite{TrefethenBau1997}`。也可以输入作者、题名片段或引用键。当前缓冲区记住选择；`C-u C-c q I` 更换书目。
2. **引用已有结果**：输入「。再看定理~」，按 `C-c q X`，选 `theorem`、`thm.bound`，得到 `\ref{thm.bound}`。定理、引理、定义分开列出；选 `equation` 会插入 `\eqref`，也可直接按小写 `C-c q x`。
3. **写新结果**：在新行输入 `若 $r=0$，则 $x=\hat x$。` 并选中这句话，按 `C-c q T` 选 `both`，在 `thm.` 后填 `zero`。原句被包进定理，光标停在证明中。输入「代入式~」，按 `C-c q x` 选 `eq.error`，再写「即得。」。不选正文时先填定理；单独写证明选 `proof`，不加编号。提示中按 `C-g` 可取消。
4. **核对版面**：`C-x C-s` 保存，`C-c q b` 确认编译，完成后在正文按 `C-c q y`。按上述顺序应见文献 [2]、定理 4 和式 (1)。`C-c q h` 可找回稿件。另存到正式项目时请同时复制书目并核对路径。

**书目操作**：选中文献后，`bib` 定位原条目，`pdf` 和 `md` 分别复用 `C-c q l` 和 `C-c q k`，只打开指定目录中已有的 `KEY.pdf` 或 `KEY.md`。示例仅带书目，不附原书或笔记。命令不使用条目里的 `file`、URL 或 DOI 打开文件，不改 Zotero。检索只读取选中并保存的本机 `.bib`，不是完整的 BibTeX 语法检查；不解析的条目可能被跳过。重键（含仅大小写不同）需先消歧。引用键以字母、数字或下划线开头，其余还能用 `. : + -`，不支持路径分隔符。

**用于自己的论文**：先在导言区定义 `theorem`、`lemma`、`definition` 等环境并提供 `proof`，可参考样稿。编号标签默认以 `thm.`、`lem.`、`def.` 开头。模板不改导言区，插入引用也不会替您声明 `\bibliography`。示例采用经典 BibTeX；使用自定义构建链时按项目规则编译。

## 五分钟试用

1. 新开 GNU Emacs。已经打开的窗口不用关，也不会被强制改动。按 `C-c q ?` 回首页。`C-c q e` 表示先按 Ctrl+c，松开，再依次按 q 和 e。
2. 按 `C-c q e`，打开一份新的中文特征值例题副本。光标已停在可输入的位置。直接按 `C-c q b`，看清命令，按提示确认。等到底部出现 `Compilation finished`，回源稿按 `C-c q p`，让系统 PDF 阅读器打开预览。切换缓冲区可用 `C-x b`。
3. 在示例注释下的空行单独输入 `lx`，按 Tab。填入「若两个对角元都增加 1，特征向量怎样变化？」按 `C-c q n` 跳到解答，写「两个特征值都增加 1，原特征向量仍适用。」按 `C-x C-s` 保存，重新编译。`lt` 是例题，`zt` 是真题。三个环境和 `solution` 需由文档定义，例稿已备好。
4. 在数学环境内按 `C-c q m`，输入 `2 1; 1 2`，得到 `bmatrix`。也能选中规则的数字表格后按同样的键。空格分列，换行或分号分行；含空格的复杂表达式请直接编辑 LaTeX。使用 `amsmath`。
5. 需要作为正式稿时，先用 `C-x C-w` 另存到自己的项目。练习稿在用户缓存中，预览 PDF 和辅助文件在 `~/.emacs.d/qingfeng/tex/`，不是发布件。主稿改名后需重新编译。学校或教学项目有专用流程时，按项目流程发布。

## 从公式到版面，再回到源码

1. **写公式**：先在 `$...$` 或 `\[...\]` 中放好光标，按 `C-c q =`。输入 `frac`、`sqrt`、`int`、`sum`、`lim` 或 `det`，按提示填写。选中的内容会作为第一个参数；中途按 `C-g` 取消，不替换原文。命令不重复插入数学定界符。
2. **试一次定积分**：选 `int`，依次填 `x^2`、`0`、`1`、`x`，得到 `\int_{0}^{1} x^2\,\mathrm{d}x`。`det` 只接受方阵，例如 `2 1; 1 2`。普通矩形矩阵仍用 `C-c q m`。请在导言区加载 `amsmath`。
3. **引用公式**：在编号环境 `equation` 中放 `\label{eq:sum}`，在正文按 `C-c q x`，选 `eq:sum`，插入 `\eqref{eq:sum}`。每次调用都通过 RefTeX 重扫。没有编号公式时请先添加标签。原生 LaTeX 模式可用，不要求安装 AUCTeX；也保留 `LaTeX-mode-hook`，未在安装 AUCTeX 的环境实测。
4. **同步预览**：保存可信本机 `.tex` 主稿，按 `C-c q b` 编译。等 `Compilation finished`，在主稿正文按 `C-c q y`，Emacs 显示当前行对应的一页 PDF。点击预览中的正文跳回源稿，在预览窗口按 `q` 关闭。需图形 Emacs 支持 PNG，并能找到 `synctex` 和 Poppler 的 `pdftoppm`。外部阅读器仍用 `C-c q p`，不会接管其点击行为。
5. **同步范围**：按主稿、PDF 和同步文件的修改时间判断是否过期。未保存、已过期或重编译后请重新同步。修改了包含文件、主题或图片后请主动重编译。仅回跳当前主稿，其他文件不会自动打开；空白处、宏展开、叠页不能保证精确定位。普通 Beamer 的 `frame` 环境按帧末行定位，可能回到 `\end{frame}`。

### 九州·金陵练习稿

`C-c q B`（大写 B）新建一份两页的 16:9 金陵练习稿，`C-c q h` 找回旧稿。第一帧给出特征向量，第二帧引用第一帧的公式。可把光标放在第二帧正文，编译后试 `C-c q y`。练习稿独立于正式课程，不能代替课程 Markdown 真源和发布流程。

需要另备清风 Beamer 主题库、XeLaTeX、Beamer、xeCJK、Noto Serif CJK SC 和 Noto Sans CJK SC。如 TeX 已能找到主题，不必设置。否则在 `~/.emacs.d/init-local.el` 中按实际位置填写：

```elisp
(setq qf-beamer-directory (expand-file-name "~/Themes/qingfeng-beamer/"))
```

该目录须含 `beamerthemejinling.sty` 和 `qfcore.sty`。仅编译直接写有 `\usetheme{jinling}` 的主稿时临时加到子进程 `TEXINPUTS`，不安装字体或改系统设置。若没有主题库，先用 `C-c q e` 的普通讲义验证同步预览。

## 从上次停笔处继续

- **练习稿**：`C-c q h`，按修改时间从新到旧选择 `特征值-*.tex`、`金陵-*.tex` 和 `论文-*/paper.tex`。只查这些缓存路径，不递归搜索，不加载备份或符号链接。`C-c q e` 始终新建副本。这里找不到未保存或已删除的内容；正式稿请及时另存。
- **正式稿**：`C-c q u` 打开最近文件，`C-c q w` 切换已打开的缓冲区。输入文件名的一部分缩小列表，上下选择、回车打开、`C-g` 取消。若输入法正在接收拼音，先关闭再输入英文文件名。
- **搜索**：在稿件中按 `C-c q /`，输入“特征值”并回车，在结果行按回车跳回原文。支持 Emacs 正则表达式。若从首页点击“查找匹配行”，先选已打开的稿件。`C-s` 可随输入即时查找；`C-c q g` 查整个项目。
- **显示**：`C-c q c` 切换本次会话的明暗主题。个人主题已启用时不自动覆盖。文本和程序缓冲区高亮当前行，状态栏显示行、列和位置。

### 私人设置

按需要从下面选取一行放进 `~/.emacs.d/init-local.el`，下次新开进程生效：

```elisp
(setq qf-theme 'modus-vivendi-tinted)  ; 默认暗色；明色为 modus-operandi-tinted，nil 不指定主题
(setq qf-vertical-completion nil)       ; 不主动启用 Fido 竖排补全
(setq qf-recent-enabled nil)            ; 不主动记录最近文件
```

默认最近文件列表只在主动调用时显示，最多保存 50 条路径到用户目录下的 `qingfeng/recentf`，权限 `0600`。过滤远端、临时目录、用户 Emacs 配置目录、清风缓存、`qf-vault` 和常见敏感文件名。路径过滤不是加密；其他普通文件名仍会落盘。若已自行启用 `recentf-mode`，沿用原设置。关闭记录不会清除旧列表；需要时用 `M-x recentf-edit-list` 审阅移除，再用 `M-x recentf-save-list` 保存。首页仍会显示自行配置的 `qf-home-links` 标题；投影前可在本机设置为 `nil`。

## 中文输入和课堂缩放

在稿件中按 `C-c q z`，输入 `zhong`，按数字 `1` 选“中”。标点保持半角。再按 `C-c q z` 关闭拼音，即可敲公式或单独一行输入 `lx` 加 Tab。这个开关只影响当前缓冲区，不切换系统输入法。原生 `Ctrl+\` 仍可用。

投影时按 `C-x C-=` 放大，`C-x C--` 缩小，`C-x C-0` 恢复。只改变当前缓冲区的显示，不改源稿和 PDF 字号。

图形界面优先用 `Noto Sans Mono CJK SC` 显示汉字及全角标点，按默认英文字宽的两倍校准。缩放时可能有像素取整差异。未安装该字体时保留系统字形。若希望始终使用系统设置，在 `~/.emacs.d/init-local.el` 中写 `(setq qf-cjk-font nil)` 后重启。

## 常用键

在 `C-c q` 后稍等看提示。`C-g` 取消；`C-h k` 后按快捷键看帮助。

| 末键 | 用途 |
| --- | --- |
| `?` / `d` / `e` | 工作台 / 同一工作台 / 新的例题副本 |
| `h` / `u` / `w` | 练习稿 / 最近文件 / 切换缓冲区 |
| `/` / `c` / `z` | 匹配行 / 明暗切换 / 拼音开关 |
| `=` / `x` / `y` / `B` | 常用公式 / 公式引用 / 同步预览 / 新建金陵练习稿 |
| `t` / `n` / `m` | 选旧教学模板 / 跳至刚插入的解答 / 填矩阵 |
| `b` / `p` | 已保存的 `.tex` 主稿用 `latexmk -xelatex` 构建 / 打开预览 |
| `P` / `I` / `T` / `X` | 论文练习稿 / 查本机书目 / 定理与证明 / 分类引用 |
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
- 旧版基准见[上游提交](https://github.com/provence2060/.emacs.d/commit/a45f86bbff5ea703351bfc0891eaa8c695a92e11)。启动加载平台和界面模块，写作、文献、计算模块按需加载，从 `../snippets/latex-mode/` 直接读 `liti`、`lianxi`、`zhenti` 三个文本，不执行旧 Lisp。主题语来自 2022 年 `init-dashboard.el`。请保留整个目录关系。
- macOS：预设 MacTeX 和 Homebrew 常用路径，使用 `open`。Mac 还需本机 Emacs、TeX 与独立可用的计算入口，不能复制 Linux 二进制。尚未在 Mac 实机测试。
- 私有调整放 `~/.emacs.d/init-local.el`，例如 `(setq qf-vault (expand-file-name "~/Notes/"))`。`qf-lab` 可改为同接口的本机可执行文件。不要把密钥写入配置。`M-x customize` 的修改另存 `custom.el`。
- 回退：临时用 `emacs -Q`。长期停用先 `ls -l ~/.emacs.d/init.el ~/.local/bin/qemacs`，确认它们是指向本目录的链接，分别改名为未占用的 `init.el.disabled` 和 `qemacs.disabled`，再重开。不要删除 `.emacs.d`、仓库或原始下载。恢复时把链接名改回即可。

离线自测（从本目录执行，测试缓存使用单独的临时目录）：

```sh
emacs -Q --batch --eval '(setq user-emacs-directory (file-name-as-directory (make-temp-file "qf-test-" t)))' -l ./init.el -l ./qf-tests.el -f ert-run-tests-batch-and-exit
```
