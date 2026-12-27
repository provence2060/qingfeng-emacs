# Qingfeng Emacs · 清风 Emacs

**1.5 · 陈峰 / Feng Chen** · GNU Emacs 30 · [中文操作指南](qingfeng/README.md) · [GPL-3.0](LICENSE)

从一道线性代数例题开始：按 `C-c q e` 打开讲义副本，输入 `lx` 后按 `TAB` 写练习，`C-c q n` 转到解答。保存后按 `C-c q b` 编译，`C-c q p` 看 PDF。预览留在用户缓存，不写入源码目录。

A keyboard-first setup for mathematics teaching, numerical experiments and research writing. Uses built-in Emacs libraries. No package bootstrap, telemetry or AI requests at startup. Tested on Ubuntu with GNU Emacs 30.2; macOS support is not hardware-tested.

**1.5 — 数值实验工作台。** 按 `C-c q E` 复制 Python、R 或 Julia 算例；在 `# %%` 段落上按 `C-c q R` 运行，`C-c q C` 打开同一脚本的控制台，`C-c q K` 结束并丢弃会话变量，`C-c q L` 把选中的数值表复制为 LaTeX `bmatrix`。控制台通过本机 `~/MathLab/lab` 运行，不在启动时执行，也不把源码发送到网络。

**1.4 — 从书目到证明。** 按 `C-c q P` 新建《残差与误差》论文练习稿和独立书目，`C-c q I` 按作者、题名、年份或键查文献，`C-c q T` 写定理与证明，`C-c q X` 分类引用。试用只需示例书目，无需个人论文库。

**1.3 — 数学写作与同步预览。** 在数学环境中按 `C-c q =` 输入公式，`C-c q x` 选择编号公式标签。编译成功后，按 `C-c q y` 在 Emacs 内查看对应的 PDF 页面，点正文返回主稿。`C-c q B`（大写 B）创建金陵练习稿，需要另备清风 Beamer 主题。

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
| `=` / `x` | Insert a formula in math mode / choose an equation label for `\eqref` |
| `y` / `B` | Preview the matching PDF page / create a 16:9 Jinling exercise (optional theme) |
| `m` | Turn `2 1; 1 2` into a LaTeX `bmatrix` |
| `b` / `j` / `p` | Build a saved `.tex` master / next diagnostic / open preview |
| `P` / `I` | New paper exercise with a bibliography / search one local BibTeX file |
| `T` / `X` | Insert a statement or proof / reference a statement or equation by type |
| `i` / `v` | RefTeX citation / cross-reference |
| `l` / `k` | At a citation key, open a paper / reading note |
| `f` / `g` / `s` | Project file / search / version control |
| `o` / `a` | Visit a local note / draft an AI question locally, without sending it |
| `E` / `R` | New numerical exercise / confirm and run a selection, `# %%` cell or current line |
| `C` / `K` / `L` | Open the script's console / stop it / copy a numeric selection as a LaTeX matrix |
| `r` | Run a saved Python, R or Julia script with an optional local MathLab wrapper |

**Numerical experiments.** Open an exercise with `E`, run the two cells in order with `R`, then try `sum(x)` in `C`. Wait for `qf>` after each submission. Each source buffer has a separate interpreter. `R` uses the current text without saving; `r` starts a fresh process from disk. `L` copies to the kill ring, which may sync with the desktop clipboard. Nothing is inserted into a paper automatically. Only run trusted code: this is not a sandbox. The console uses stdin for its protocol and does not support interactive input from the submitted program.

**Research writing.** `P` copies [paper.tex](qingfeng/paper.tex) and [references.bib](qingfeng/references.bib) into a new cache directory. With `I`, choose the saved `.bib`, filter by author, year, title or key, then cite, visit the entry, or open an existing local paper or note. `C-u C-c q I` switches files. No background indexing, downloads or bibliography edits. This is a picker for entries recognized by Emacs, not a validator. The sample uses classic BibTeX and `amsthm`. In your own document, define the environments and bibliography first. `T` can wrap selected text; `X` inserts `\ref` or `\eqref` according to the RefTeX label type.

**Math and SyncTeX.** In LaTeX math mode, choose `frac`, `sqrt`, `int`, `sum`, `lim` or `det`. A selection supplies the first argument. Use `amsmath` for matrices and equation references. RefTeX scans labels when requested. This works with native LaTeX mode and does not install AUCTeX. The optional `LaTeX-mode-hook` path was not tested with AUCTeX installed.

Save and build a trusted local `.tex` master first. Graphical Emacs with PNG support, `synctex` and Poppler’s `pdftoppm` are needed for the one-page preview. Click the rendered text to return to the master, or press `q` in the preview window to close it. Beamer may map a whole frame to its closing line; overlays and included files are not individually addressed. Rebuild after changing dependencies. Use `C-c q p` for the ordinary external viewer.

**Optional Jinling example.** Requires XeLaTeX, Beamer, xeCJK, Noto Serif/Sans CJK SC and a separate Qingfeng Beamer installation. The theme library is not bundled. If it is not on TeX’s search path, set `qf-beamer-directory` in `init-local.el` to the local theme directory containing `beamerthemejinling.sty` and `qfcore.sty`. This is an editing exercise, not a course publishing pipeline.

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

## 可选实测 / MathLab integration

The separate [integration tests](qingfeng/qf-lab-integration.el) execute trusted samples, deliberately stop calculations and check the interpreter PIDs on Ubuntu. Run only after reviewing the code and configuring the local launcher. Its Python console must accept `core python -B -I -u DRIVER TOKEN`; R and Julia use the same prefixes as whole-file execution, followed by `DRIVER TOKEN`. The examples need NumPy, base R and Julia's LinearAlgebra. No runtime is installed by the editor.

```sh
emacs -Q --batch --eval '(setq user-emacs-directory (file-name-as-directory (make-temp-file "qf-real-" t)) temporary-file-directory user-emacs-directory)' \
  -l qingfeng/init.el -l qingfeng/qf-lab-integration.el -f ert-run-tests-batch-and-exit
```

## 继承与借鉴 / Provenance

1.5 由陈峰维护。1.1–1.4 所列源码和原文于 2026-12-27 核对。仅三个教学模板取自旧仓；不加载旧包管理器或整套第三方配置。

- [provence2060/.emacs.d · S-EMACS](https://github.com/provence2060/.emacs.d/tree/a45f86bbff5ea703351bfc0891eaa8c695a92e11/snippets/latex-mode), derived from [MatthewZMD/M-EMACS](https://github.com/MatthewZMD/.emacs.d). The three original snippets and GPL license are retained. The keyboard workbench continues the earlier dashboard’s motto.
- [Steve Purcell, emacs.d](https://github.com/purcell/emacs.d/blob/0d607186baf20afc30ef7e6a9e8f6413f480af8f/init.el#L19): small feature modules, separate local settings and startup timing.
- [陈斌, 一年成为 Emacs 高手](https://github.com/redguardtoo/mastering-emacs-in-one-year-guide/blob/b1cbf9042d1cff7ed3932d47a0a96632a80c64bc/guide-zh.org#L206-L248) and [emacs.d](https://github.com/redguardtoo/emacs.d/blob/bcfc32d9ea6fc1ef0784e9b5c8e0e3bf98c22e1a/init.el#L163-L168): prioritize repeated tasks such as returning from a build to the next error, and measure startup.
- N. J. Higham, [My Dot Emacs](https://nhigham.com/2015/06/18/my-dot-emacs/), [Managing BibTeX Files with Emacs](https://nhigham.com/2016/01/06/managing-bibtex-files-with-emacs/) and [dot-emacs](https://github.com/higham/dot-emacs/blob/3bc53cce471ec9f6b4b08fb5b32ad19761468d42/.emacs#L3298-L3364): [typed RefTeX labels](https://github.com/higham/dot-emacs/blob/3bc53cce471ec9f6b4b08fb5b32ad19761468d42/.emacs#L3649) and the citation-to-paper/notes workflow. This implementation uses local filenames instead of requiring a bibliography frontend.

- 1.2 · Steve Purcell, [init-minibuffer.el](https://github.com/purcell/emacs.d/blob/0d607186baf20afc30ef7e6a9e8f6413f480af8f/lisp/init-minibuffer.el) and [init-recentf.el](https://github.com/purcell/emacs.d/blob/0d607186baf20afc30ef7e6a9e8f6413f480af8f/lisp/init-recentf.el): vertical candidates and local history filtering. Qingfeng uses built-in Fido and Occur, not Vertico or Consult.
- 1.2 · GNU Emacs 30.2 (local libraries `icomplete`, `recentf`, `replace`, `hl-line`, `quail/PY`, `set-fontset-font` documentation), [Modus Themes by Protesilaos Stavrou](https://protesilaos.com/emacs/modus-themes): built-in navigation, Pinyin, font selection and the two tinted themes. Verified against the installed Emacs libraries on 2026-12-27.

- 1.3 · GNU Emacs 30.2 (`reftex`, `reftex-parse`, `posn-object-x-y`, `posn-object-width-height`, `create-image`), Jérôme Laurens, SyncTeX (`synctex help view` and `synctex help edit`, TeX Live 2026), and Poppler `pdftoppm`: label selection, single-page rendering and conversion from scaled image coordinates to 72-point PDF coordinates. Verified locally 2026-12-27.
- 1.3 · Qingfeng Beamer, Jinling theme (local reference `beamerthemejinling.sty`, `qfcore.sty` and `examples/demo-jinling.tex`, verified 2026-12-27): 16:9 frame conventions; the exercise uses xeCJK directly with Noto CJK fonts. No theme source is redistributed.

- 1.4 · N. J. Higham, *Managing BibTeX Files with Emacs* and *dot-emacs* (links above, design references retained from 1.3): typed labels and moving from a citation to reading material. The single-file picker and exercise are local implementations.
- 1.4 · GNU Emacs 30.2, `textmodes/bibtex.el` (`bibtex-map-entries`, `bibtex-parse-entry`, `bibtex-search-entry`) and RefTeX; American Mathematical Society, `amsthm.sty` v2.20.6; BibTeX `plain.bst` (TeX Live 2026). Local source checks and exercise builds, 2026-12-27: entry fields, label types, proof environments and numbered references. An unterminated last entry stalled iteration on Emacs 30.2; only the temporary parsing copy receives a final newline.

- 1.5 · GNU Emacs 30.2, local `comint`, `hex-util`, `set-process-sentinel` and `interrupt-process` documentation and behavior, checked 2026-12-28: pipe input, output framing and transcript cleanup. [Offline regression cases](qingfeng/qf-tests.el) include a record separator before a split marker.
- 1.5 · Qingfeng Emacs, [linear system examples](qingfeng/examples) and [local integration tests](qingfeng/qf-lab-integration.el), 2026-12-28. Python 3.12.16 / NumPy 2.5.5, R 4.6.2 and Julia 1.13.5 via MathLab: one system, separate processes, error recovery, termination and fresh variables. The launcher and local environments are not part of this repository.
