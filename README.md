# Qingfeng Emacs · 清风 Emacs

**1.2 · 陈峰 / Feng Chen** · GNU Emacs 30 · [中文操作指南](qingfeng/README.md) · [GPL-3.0](LICENSE)

从一道线性代数例题开始：按 `C-c q e` 打开讲义副本，输入 `lx` 后按 `TAB` 写练习，`C-c q n` 转到解答。保存后按 `C-c q b` 编译，`C-c q p` 看 PDF。预览留在用户缓存，不写入源码目录。

A keyboard-first setup for mathematics teaching, numerical experiments and research writing. Uses built-in Emacs libraries. No package bootstrap, telemetry or AI requests at startup. Tested on Ubuntu with GNU Emacs 30.2; macOS support is not hardware-tested.

**1.2 — 从上次停笔的地方继续。** 工作台支持找回练习稿、最近文件、切换稿件、查找匹配行和明暗主题。`C-c q h` 重新打开已保存的练习稿，`C-c q e` 始终新建副本。用 `C-c q z` 开关内置中文拼音，不改系统输入法。

## 安装 / Install

先试用，退出即恢复原入口。以下命令在一个全新的目录中运行，不要把仓库克隆到已有的 `~/.emacs.d`。Use a fresh checkout and an isolated settings directory for the first run:

```sh
git clone https://github.com/provence2060/qingfeng-emacs.git
cd qingfeng-emacs
trial=$(mktemp -d)
ln -s "$PWD/qingfeng/init.el" "$trial/init.el"
emacs --init-directory="$trial"
```

常用安装：仅在没有其他 Emacs 启动配置时执行。已有配置请先备份并处理冲突。Keep the checkout in place. For a fresh installation only, link the entry point and optional `qemacs` launcher:

```sh
mkdir -p ~/.emacs.d ~/.local/bin
ln -s "$PWD/qingfeng/init.el" ~/.emacs.d/init.el
ln -s "$PWD/qingfeng/qemacs" ~/.local/bin/qemacs
```

临时绕过配置用 `emacs -Q`。长期停用时先核对 `ls -l`，仅移走刚创建的链接，恢复原入口。No daemon or login service is installed. `qemacs` reuses a server only after you start it.

## 用法 / Daily workflow

Press `C-c q`, then a letter; `?` returns to the workbench. `C-g` cancels. The interface and example are in Chinese.

| Key | Action |
| --- | --- |
| `h` / `u` / `w` | Resume a saved exercise / recent local files / switch buffers |
| `/` / `c` / `z` | List matching lines (regexp) / toggle light and dark / toggle Pinyin |
| `e` / `t` / `n` | Example copy / teaching template (`lt`, `lx`, `zt` + Tab) / answer |
| `m` | Turn `2 1; 1 2` into a LaTeX `bmatrix` |
| `b` / `j` / `p` | Build a saved `.tex` master / next diagnostic / open preview |
| `i` / `v` | RefTeX citation / cross-reference |
| `l` / `k` | At a citation key, open a paper / reading note |
| `f` / `g` / `s` | Project file / search / version control |
| `o` / `a` | Visit a local note / draft an AI question locally, without sending it |
| `r` | Run a saved Python, R or Julia script with an optional local MathLab wrapper |

**Local history.** The default `recentf` setup keeps up to 50 paths in `qingfeng/recentf` under the Emacs user directory (mode `0600`). It excludes remote, temporary and configuration paths, the configured vault and exercise cache. Filenames are not shown on the home screen. Set `(setq qf-recent-enabled nil)` in `init-local.el` before startup to opt out; this does not erase existing records. See the [Chinese guide](qingfeng/README.md) for settings and rollback.

**按引用键找资料。** 例如在 `\cite{Higham2002,Smith:2020}` 中把光标放在 `Higham2002` 上，`C-c q l` 打开 `Higham2002.pdf`，`C-c q k` 打开 `Higham2002.md`。也支持 `[@Higham2002]` 和选中单个键。文件须已存在；不扫描子目录、不创建笔记、不修改 Zotero。未设置目录时按次选择。可以在 `~/.emacs.d/init-local.el` 中配置：

```elisp
(setq qf-paper-directory (expand-file-name "~/Papers/")
      qf-reading-directory (expand-file-name "~/Notes/Reading/")
      qf-vault (expand-file-name "~/Notes/")
      qf-home-links '(("Reading index" . "Reading/index.md")))
```

Only the named `KEY.pdf` and `KEY.md` are looked up in the configured local directories. Keys start with a letter, digit or underscore and may also contain `.:+-`. Keep local paths outside the repository. Drafts include only your prompt, mode information and the active selection.

**Optional dependencies.** The example needs `latexmk`, XeLaTeX, `ctex`, Fandol fonts and AMS packages. Build only trusted files; the preview does not load project `.latexmkrc` files. Opening PDFs uses `xdg-open` or macOS `open`. Running scripts requires a separate executable `qf-lab` (default `~/MathLab/lab`) accepting `core python -B FILE`, `stats-r Rscript --vanilla FILE` or `julia FILE`. No runtimes or user data are bundled.

## 离线测试 / Offline tests

```sh
emacs -Q --batch --eval '(setq user-emacs-directory (file-name-as-directory (make-temp-file "qf-test-" t)))' \
  -l qingfeng/init.el -l qingfeng/qf-tests.el -f ert-run-tests-batch-and-exit
```

## 继承与借鉴 / Provenance

1.2 由陈峰维护。以下源码和原文于 2026-12-27 核对。仅三个教学模板取自旧仓；不加载旧包管理器或整套第三方配置。

- [provence2060/.emacs.d · S-EMACS](https://github.com/provence2060/.emacs.d/tree/a45f86bbff5ea703351bfc0891eaa8c695a92e11/snippets/latex-mode), derived from [MatthewZMD/M-EMACS](https://github.com/MatthewZMD/.emacs.d). The three original snippets and GPL license are retained. The keyboard workbench continues the earlier dashboard’s motto.
- [Steve Purcell, emacs.d](https://github.com/purcell/emacs.d/blob/0d607186baf20afc30ef7e6a9e8f6413f480af8f/init.el#L19): small feature modules, separate local settings and startup timing.
- [陈斌, 一年成为 Emacs 高手](https://github.com/redguardtoo/mastering-emacs-in-one-year-guide/blob/b1cbf9042d1cff7ed3932d47a0a96632a80c64bc/guide-zh.org#L206-L248) and [emacs.d](https://github.com/redguardtoo/emacs.d/blob/bcfc32d9ea6fc1ef0784e9b5c8e0e3bf98c22e1a/init.el#L163-L168): prioritize repeated tasks such as returning from a build to the next error, and measure startup.
- N. J. Higham, [My Dot Emacs](https://nhigham.com/2015/06/18/my-dot-emacs/), [Managing BibTeX Files with Emacs](https://nhigham.com/2016/01/06/managing-bibtex-files-with-emacs/) and [dot-emacs](https://github.com/higham/dot-emacs/blob/3bc53cce471ec9f6b4b08fb5b32ad19761468d42/.emacs#L3298-L3364): [typed RefTeX labels](https://github.com/higham/dot-emacs/blob/3bc53cce471ec9f6b4b08fb5b32ad19761468d42/.emacs#L3649) and the citation-to-paper/notes workflow. This implementation uses local filenames instead of requiring a bibliography frontend.

- 1.2 · Steve Purcell, [init-minibuffer.el](https://github.com/purcell/emacs.d/blob/0d607186baf20afc30ef7e6a9e8f6413f480af8f/lisp/init-minibuffer.el) and [init-recentf.el](https://github.com/purcell/emacs.d/blob/0d607186baf20afc30ef7e6a9e8f6413f480af8f/lisp/init-recentf.el): vertical candidates and local history filtering. Qingfeng uses built-in Fido and Occur, not Vertico or Consult.
- 1.2 · GNU Emacs 30.2 (local libraries `icomplete`, `recentf`, `replace`, `hl-line`, `quail/PY`, `set-fontset-font` documentation), [Modus Themes by Protesilaos Stavrou](https://protesilaos.com/emacs/modus-themes): built-in navigation, Pinyin, font selection and the two tinted themes. Verified against the installed Emacs libraries on 2026-12-27.
