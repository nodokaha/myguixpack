# myguixpack

## これは何か

myguixpack は、GNU Guix のチャンネルです。Guix 本体とは別に用意したパッケージ定義を集めたリポジトリで、チャンネルとして登録すると、ここにあるパッケージを `guix package` などの通常の Guix コマンドで検索・インストール・ビルドできます。

このチャンネルは nonguix チャンネルに依存します。依存は `.guix-channel` ファイルに宣言してあるため、`guix pull` のときに自動で一緒に取得されます。nonguix を自分で追加する必要はありません。

## チャンネルを追加する

`~/.config/guix/channels.scm` に、次の内容を書きます。ファイルがまだ無い場合は新規作成してください。

```scheme
(cons* (channel
        (name 'myguixpack)
        (url "https://github.com/nodokaha/myguixpack")
        (branch "master"))
       %default-channels)
```

すでに `channels.scm` がある場合は、上記の `(channel ...)` の部分を、既存のチャンネル一覧に追加してください。特定のコミットに固定する場合は、channel に `(commit "<コミットの完全な SHA>")` を追加します。

追加したら、チャンネルを取得します。

```sh
guix pull
```

## 使い方

パッケージを探す:

```sh
guix search emacs-teco
```

パッケージをインストールする:

```sh
guix package -i emacs-teco
```

Guix 本体にも同じ名前のパッケージがある場合は、モジュールと変数名を指定して、このチャンネルの定義を直接使います。たとえば `(kde)` モジュールの `krita/fixed` をビルドするには:

```sh
guix build -e '(@ (kde) krita/fixed)'
```

マニフェストファイルで使う場合は、モジュールを読み込んで変数を直接書きます:

```scheme
(use-modules (gnu packages)
             (kde)
             (myemacspack))

(packages->manifest
 (list krita/fixed
       emacs-teco))
```

## モジュール一覧

| ファイル | モジュール | 内容 | パッケージ数 |
| --- | --- | --- | ---: |
| `audio.scm` | `(audio)` | オーディオ関連パッケージ | 165 |
| `cargo.scm` | `(cargo)` | Rust の Cargo ビルドシステム定義 | 0 |
| `cm.scm` | `(cm)` | Common Music / Grace | 2 |
| `cybersecurity.scm` | `(cybersecurity)` | セキュリティ関連ツール | 9 |
| `dotnet.scm` | `(dotnet)` | .NET SDK と OmniSharp | 3 |
| `emacs.scm` | `(emacs)` | Emacs 本体 | 17 |
| `emacs-xyz.scm` | `(emacs-xyz)` | Emacs の拡張パッケージ | 1381 |
| `engineering.scm` | `(engineering)` | エンジニアリング関連パッケージ | 85 |
| `fcitx5.scm` | `(fcitx5)` | Fcitx 5 入力メソッド | 13 |
| `howdy.scm` | `(howdy)` | 顔認証 Howdy とその依存パッケージ | 3 |
| `kde.scm` | `(kde)` | KDE パッケージの調整版（krita など） | 5 |
| `loko.scm` | `(loko)` | Loko Scheme | 1 |
| `myemacspack.scm` | `(myemacspack)` | Emacs 拡張パッケージ | 3 |
| `polkit-ck.scm` | `(polkit-ck)` | ConsoleKit2 と ConsoleKit 連携の polkit | 3 |
| `scheme.scm` | `(scheme)` | Scheme 処理系 | 23 |
| `shirudo.scm` | `(shirudo)` | Shirudo | 2 |
| `shirudo-deps.scm` | `(shirudo-deps)` | Shirudo の依存パッケージ | 5 |
| `shirudo-system.scm` | `(shirudo-system)` | Guix System 向け Shirudo operator サービス定義 | 0 |

パッケージ定義は合計 1720 件です。

## パッケージ一覧

モジュールごとに、定義しているパッケージ変数名を一覧にします。

<details>
<summary><code>(audio)</code>（165 件）</summary>

`opensles`、`wildmidi`、`webrtc-audio-processing`、`vo-aacenc`、`tinyalsa`、`libgme`、`libopenmpt`、`libofa`、`libtimidity`、`vo-amrwbenc`、`opencore-amr`、`alsa-modular-synth`、`aubio`、`dsp`、`qm-dsp`、`ardour`、`audacity`、`tenacity`、`audiofile`、`autotalent`、`azr3`、`calf`、`caps-plugins-lv2`、`iir`、`infamous-plugins`、`snapcast`、`swh-plugins`、`swh-plugins-lv2`、`libdjinterop`、`tao`、`tao-synth`、`csound`、`midicomp`、`clalsadrv`、`amb-plugins`、`mcp-plugins`、`rev-plugins`、`fil-plugins`、`ste-plugins`、`vco-plugins`、`wah-plugins`、`g2reverb`、`fluidsynth`、`faad2`、`faust`、`faust-0.9.67`、`faust-2`、`freepats`、`freepats-gm`、`guitarix`、`guitarix-lv2`、`rakarrack`、`ir`、`jack-1`、`jack-2`、`jack-example-tools`、`jacktrip`、`jalv`、`ladspa`、`libbs2b`、`ladspa-bs2b`、`liblo`、`rtaudio`、`python-pyaudio`、`python-pulsectl`、`python-pyliblo`、`python-soundfile`、`python-python3-midi`、`audio-to-midi`、`lilv`、`lv2`、`ttl2c`、`lv2-mda-piano`、`lv2-mda-epiano`、`lvtk-2`、`lvtk-1`、`lvtk`、`openal`、`freealut`、`alure`、`patchage`、`pcaudiolib`、`qjackctl`、`qjackrcd`、`supercollider`、`libshout-idjc`、`resample`、`rubberband`、`rtmidi`、`rtmidi-4.0`、`sratom`、`suil`、`libebur128`、`timidity++`、`vamp`、`libsbsms`、`libkeyfinder`、`wavpack`、`libmixed`、`libmodplug`、`libxmp`、`xmp`、`soundtouch`、`sox`、`soxr`、`twolame`、`portaudio`、`qsynth`、`rsound`、`xjackfreak`、`zita-convolver`、`zita-resampler`、`zita-alsa-pcmi`、`cuetools`、`mp3guessenc`、`shntool`、`dcadec`、`drc`、`bs1770gain`、`r128gain`、`filteraudio`、`gsm`、`python-pyalsaaudio`、`ldacbt`、`bluez-alsa`、`snd`、`noise-repellent`、`lv2-speech-denoiser`、`cli-visualizer`、`cava`、`fluid-3`、`libfdk`、`libfreeaptx`、`libopenshot-audio`、`faudio`、`gnaural`、`darkice`、`libltc`、`ttaenc`、`libsoundio`、`redkite`、`carla`、`carla-2.6`、`ecasound`、`libaudec`、`lv2lint`、`lv2toweb`、`ztoolkit`、`ztoolkit-rsvg`、`libinstpatch`、`lsp-dsp-lib`、`codec2`、`mbelib`、`ableton-link`、`butt`、`siggen`、`python-pysox`、`python-resampy`、`python-librosa`、`mda-lv2`、`libodiosacd`、`odio-sacd`、`qpwgraph`、`streamripper`、`cubeb`

</details>

<details>
<summary><code>(cargo)</code>（0 件）</summary>

パッケージ定義はありません。`cargo-build-system` などのビルドシステム定義を提供します。

</details>

<details>
<summary><code>(cm)</code>（2 件）</summary>

`grace`、`grace-3.9.0`

</details>

<details>
<summary><code>(cybersecurity)</code>（9 件）</summary>

`blacksmith`、`python-colored-traceback`、`python-ropgadget`、`python-rpyc`、`python-unicorn`、`pwntools`、`guile-z3`、`emacs-capstone`、`iaito`

</details>

<details>
<summary><code>(dotnet)</code>（3 件）</summary>

`omnisharp`、`dotnet`、`dotnet-core-3.1`

</details>

<details>
<summary><code>(emacs)</code>（17 件）</summary>

`emacs-minimal`、`emacs-no-x`、`emacs`、`emacs-pgtk`、`emacs-xwidgets`、`emacs-pgtk-xwidgets`、`emacs-motif`、`emacs-no-x-toolkit`、`emacs-wide-int`、`emacs-next-minimal`、`emacs-next`、`emacs-next-pgtk`、`emacs-next-pgtk-xwidgets`、`emacs-next-tree-sitter`、`guile-emacs`、`m17n-db`、`m17n-lib`

</details>

<details>
<summary><code>(emacs-xyz)</code>（1381 件）</summary>

`emacs-ac-ispell`、`emacs-ac-php`、`emacs-ace-jump-helm-line`、`emacs-bookmark-plus`、`emacs-cfrs`、`emacs-geiser`、`emacs-gptel`、`emacs-chatgpt-shell`、`emacs-geiser-guile`、`emacs-ac-geiser`、`emacs-geiser-gauche`、`emacs-geiser-racket`、`emacs-geiser-chez`、`emacs-vc-hgcmd`、`emacs-telephone-line`、`emacs-inspector`、`emacs-treebundel`、`emacs-tree-inspector`、`emacs-terminal-here`、`emacs-treeview`、`emacs-hide-lines`、`emacs-hgignore-mode`、`emacs-hsluv`、`emacs-platformio-mode`、`emacs-hyperbole`、`emacs-vlf`、`emacs-hg-histedit`、`emacs-package-build`、`emacs-paredit`、`emacs-puni`、`emacs-pug-mode`、`emacs-spaceline-all-the-icons`、`emacs-snow`、`emacs-spongebob`、`emacs-prism`、`emacs-project`、`emacs-project-mode-line-tag`、`emacs-git-modes`、`emacs-with-editor`、`emacs-libgit`、`emacs-magit`、`emacs-magit-svn`、`emacs-magit-popup`、`emacs-magit-annex`、`emacs-malyon`、`emacs-mct`、`emacs-fzf`、`emacs-pacfiles-mode`、`emacs-minions`、`emacs-nano-modeline`、`emacs-moody`、`emacs-acme-theme`、`emacs-theme-magic`、`emacs-vscode-dark-plus`、`emacs-theme-sorcery`、`emacs-suneater-theme`、`emacs-treepy`、`emacs-typing`、`emacs-speed-type`、`emacs-graphql`、`emacs-graphql-mode`、`emacs-ghq`、`emacs-ghub`、`emacs-typit`、`emacs-scribble-mode`、`emacs-shroud`、`emacs-solidity`、`emacs-unpackaged-el`、`emacs-haskell-mode`、`emacs-dante`、`emacs-flycheck`、`emacs-fb2-reader`、`emacs-flymake-collection`、`emacs-flymake-guile`、`emacs-flymake-popon`、`emacs-flymake-flycheck`、`emacs-flymake-quickdef`、`emacs-flymake-kondor`、`emacs-flymake-shellcheck`、`emacs-a`、`emacs-abyss-theme`、`emacs-ace-jump-mode`、`emacs-ahg`、`emacs-alarm-clock`、`emacs-anaphora`、`emacs-xah-fly-keys`、`emacs-xr`、`emacs-ample-regexps`、`emacs-airline-themes`、`emacs-ample-theme`、`emacs-reformatter`、`emacs-relative-buffers`、`emacs-relint`、`emacs-bug-hunter`、`emacs-w3m`、`emacs-wget`、`emacs-eww-lnum`、`emacs-emms`、`emacs-emms-mode-line-cycle`、`emacs-emprise`、`emacs-marginalia-emprise`、`emacs-eradio`、`emacs-ace-link`、`emacs-app-launcher`、`emacs-alchemist`、`emacs-auto-compile`、`emacs-auto-sudoedit`、`emacs-read-only-cfg`、`emacs-rebecca-theme`、`emacs-bbdb`、`emacs-bbdb-vcard`、`emacs-eweouz`、`emacs-beacon`、`emacs-paradox`、`emacs-carp`、`emacs-counsel-bbdb`、`emacs-bluetooth`、`emacs-aggressive-indent`、`emacs-gc-stats`、`emacs-gcmh`、`emacs-ctrlf`、`emacs-dhall-mode`、`emacs-link-hint`、`emacs-ag`、`emacs-aio`、`emacs-async`、`emacs-auctex`、`emacs-latex-extra`、`emacs-autothemer`、`emacs-howm`、`emacs-bm`、`emacs-calfw`、`emacs-caml`、`emacs-caps-lock`、`emacs-chocolate-theme`、`emacs-chronometrist`、`emacs-citeproc-el`、`emacs-corfu`、`emacs-corfu-doc`、`emacs-corfu-candidate-overlay`、`emacs-cape`、`emacs-direnv`、`emacs-elf-mode`、`emacs-org-fc`、`emacs-font-lock+`、`emacs-font-lock-studio`、`emacs-fontaine`、`emacs-form-feed`、`emacs-xcscope`、`emacs-ggtags`、`emacs-go-mode`、`emacs-google-maps`、`emacs-nominatim`、`emacs-org-street`、`emacs-graphviz-dot-mode`、`emacs-imenu-list`、`emacs-imenu-anywhere`、`emacs-mmm-mode`、`emacs-mmt`、`emacs-tablist`、`emacs-djvu`、`emacs-djvu3`、`emacs-pabbrev`、`emacs-pdf-tools`、`emacs-saveplace-pdf-view`、`emacs-sakura-theme`、`emacs-pdfgrep`、`emacs-dash`、`emacs-bui`、`emacs-guix`、`emacs-build-farm`、`emacs-d-mode`、`emacs-extempore-mode`、`emacs-external-completion`、`emacs-kakoune`、`emacs-kana`、`emacs-kanji`、`emacs-kbd`、`emacs-keycast`、`emacs-keyfreq`、`emacs-ligature`、`emacs-olivetti`、`emacs-undo-tree`、`emacs-undo-fu`、`emacs-undo-fu-session`、`emacs-s`、`emacs-inflections`、`emacs-blight`、`emacs-symon`、`emacs-lemon`、`emacs-sx`、`emacs-skempo`、`emacs-toc-org`、`emacs-toml-mode`、`emacs-twittering-mode`、`emacs-f`、`emacs-fountain-mode`、`emacs-fringe-helper`、`emacs-git-gutter`、`emacs-git-gutter-fringe`、`emacs-git-link`、`emacs-frowny`、`emacs-apache-mode`、`emacs-apheleia`、`emacs-git-timemachine`、`emacs-minitest`、`emacs-gdscript-mode`、`emacs-el-mock`、`emacs-ecukes`、`emacs-ef-themes`、`emacs-espuds`、`emacs-spark`、`emacs-spray`、`emacs-es-mode`、`emacs-expand-region`、`emacs-explain-pause-mode`、`emacs-filladapt`、`emacs-fill-column-indicator`、`emacs-grep-a-lot`、`emacs-fd`、`emacs-ripgrep`、`emacs-rg`、`emacs-inf-ruby`、`emacs-zeno-theme`、`emacs-zig-mode`、`emacs-znc`、`emacs-erc-status-sidebar`、`emacs-shut-up`、`emacs-undercover`、`emacs-paren-face`、`emacs-page-break-lines`、`emacs-simple-httpd`、`emacs-skewer-mode`、`emacs-litable`、`emacs-literate-elisp`、`emacs-calc-currency`、`emacs-literate-calc-mode`、`emacs-standard-dirs`、`emacs-string-inflection`、`emacs-stripe-buffer`、`emacs-org-beautify-theme`、`emacs-org-books`、`emacs-org-chef`、`emacs-org-inline-pdf`、`emacs-org-rainbow-tags`、`emacs-org-rich-yank`、`emacs-org-fancy-priorities`、`emacs-org-fragtog`、`emacs-ob-erlang`、`emacs-ob-go`、`emacs-ob-restclient`、`emacs-org-now`、`emacs-orgmdb`、`emacs-rich-minority`、`emacs-robe`、`emacs-robot-mode`、`emacs-robot-log`、`emacs-robots-txt-mode`、`emacs-roguel-ike`、`emacs-rspec`、`emacs-mode-line-bell`、`emacs-mode-line-idle`、`emacs-nyan-mode`、`emacs-smart-mode-line`、`emacs-sqlite`、`emacs-sqlite3-api`、`emacs-pretty-speedbar`、`emacs-sr-speedbar`、`emacs-shell-switcher`、`emacs-shx`、`emacs-names`、`emacs-nameless`、`emacs-evil-leader`、`emacs-evil-tex`、`emacs-evil-textobj-syntax`、`emacs-flycheck-flow`、`emacs-flycheck-grammalecte`、`emacs-flycheck-guile`、`emacs-flycheck-ledger`、`emacs-flycheck-rust`、`emacs-flycheck-package`、`emacs-flymake-proselint`、`emacs-elisp-demos`、`emacs-docker-compose-mode`、`emacs-dvc`、`emacs-sudo-edit`、`emacs-subed`、`emacs-miniedit`、`emacs-ob-ipython`、`emacs-ob-async`、`emacs-ol-notmuch`、`emacs-debbugs`、`emacs-piem`、`emacs-ert-expectations`、`emacs-deferred`、`emacs-butler`、`emacs-zmq`、`emacs-tup-mode`、`emacs-compat`、`emacs-company`、`emacs-company-box`、`emacs-company-posframe`、`emacs-irony-mode`、`emacs-irony-mode-server`、`emacs-company-irony`、`emacs-flycheck-irony`、`emacs-irony-eldoc`、`emacs-company-quickhelp`、`emacs-math-symbol-lists`、`emacs-math-preview`、`emacs-company-coq`、`emacs-company-math`、`emacs-compdef`、`emacs-icomplete-vertical`、`emacs-handle`、`emacs-nswbuff`、`emacs-phi-search`、`emacs-phi-search-mc`、`emacs-multiple-cursors`、`emacs-multifiles`、`emacs-mc-extras`、`emacs-substitute`、`emacs-typo`、`emacs-company-lsp`、`emacs-scala-mode`、`emacs-sbt-mode`、`emacs-scheme-complete`、`emacs-scel`、`emacs-soothe-theme`、`emacs-company-auctex`、`emacs-mit-scheme-doc`、`emacs-constants`、`emacs-tagedit`、`emacs-slime`、`emacs-popup`、`emacs-popup-kill-ring`、`emacs-popper`、`emacs-pydoc`、`emacs-python-black`、`emacs-py-isort`、`emacs-python-environment`、`emacs-jedi`、`emacs-company-jedi`、`emacs-elquery`、`emacs-cov`、`emacs-puppet-mode`、`emacs-purescript-mode`、`emacs-new-purescript-mode`、`emacs-god-mode`、`emacs-jinja2-mode`、`emacs-jinx`、`emacs-jit-spell`、`emacs-company-cabal`、`emacs-rfcview`、`emacs-ffap-rfc-space`、`emacs-feature-mode`、`emacs-org-bullets`、`emacs-org-appear`、`emacs-org-dailies`、`emacs-org-drill`、`emacs-anki-editor`、`emacs-org-mime`、`emacs-org-msg`、`emacs-org-superstar`、`emacs-org-pandoc-import`、`emacs-org-pomodoro`、`emacs-org-sidebar`、`emacs-org-trello`、`emacs-org-tanglesync`、`emacs-company-flow`、`emacs-habitica`、`emacs-atom-one-dark-theme`、`emacs-zenburn-theme`、`emacs-moe-theme-el`、`emacs-solarized-theme`、`emacs-color-theme-solarized`、`emacs-poet-theme`、`emacs-ahungry-theme`、`emacs-color-theme-modern`、`emacs-gruvbox-theme`、`emacs-spacegray-theme`、`emacs-org-cv`、`emacs-ox-gfm`、`emacs-2048-game`、`emacs-chess`、`emacs-4clojure`、`emacs-base16-theme`、`emacs-solaire-mode`、`emacs-embark`、`emacs-prescient`、`emacs-selectrum`、`emacs-orderless`、`emacs-consult`、`emacs-consult-bibtex`、`emacs-consult-dir`、`emacs-consult-notmuch`、`emacs-consult-org-roam`、`emacs-consult-eglot`、`emacs-consult-flycheck`、`emacs-eglot-tempel`、`emacs-consult-xdg-recent-files`、`emacs-consult-yasnippet`、`emacs-marginalia`、`emacs-smartparens`、`emacs-dumbparens`、`emacs-highlight-symbol`、`emacs-symbol-overlay`、`emacs-hl-todo`、`emacs-perspective`、`emacs-persp-mode`、`emacs-eyebrowse`、`emacs-test-simple`、`emacs-load-relative`、`emacs-loc-changes`、`emacs-loccur`、`emacs-realgud`、`emacs-rmsbolt`、`emacs-request`、`emacs-rudel`、`emacs-hydra`、`emacs-pretty-hydra`、`emacs-interleave`、`emacs-major-mode-hydra`、`emacs-ivy`、`emacs-counsel`、`emacs-sway`、`emacs-sweet-theme`、`emacs-swiper`、`emacs-ivy-xref`、`emacs-ivy-pass`、`emacs-ivy-yasnippet`、`emacs-ivy-rich`、`emacs-avy`、`emacs-ace-window`、`emacs-windsize`、`emacs-window-purpose`、`emacs-iedit`、`emacs-zoutline`、`emacs-lispy`、`emacs-lispyville`、`emacs-function-args`、`emacs-lpy`、`emacs-clojure-mode`、`emacs-clj-deps-new`、`emacs-clj-refactor`、`emacs-clojure-snippets`、`emacs-anakondo`、`emacs-epl`、`emacs-counsel-jq`、`emacs-counsel-notmuch`、`emacs-counsel-projectile`、`emacs-qml-mode`、`emacs-queue`、`emacs-quickrun`、`emacs-pkg-info`、`emacs-spinner`、`emacs-sparql-mode`、`emacs-sphinx-doc`、`emacs-better-defaults`、`emacs-undohist-el`、`emacs-eprime`、`emacs-julia-mode`、`emacs-julia-repl`、`emacs-julia-snail`、`emacs-smex`、`emacs-js2-mode`、`emacs-js-comint`、`emacs-nodejs-repl`、`emacs-typescript-mode`、`emacs-tide`、`emacs-markdown-mode`、`emacs-evil-markdown`、`emacs-edit-indirect`、`emacs-projectile`、`emacs-skeletor`、`emacs-elfeed`、`emacs-elfeed-goodies`、`emacs-elfeed-org`、`emacs-elfeed-protocol`、`emacs-elfeed-score`、`emacs-el-x`、`emacs-epithet`、`emacs-eterm-256color`、`emacs-mocker`、`emacs-find-file-in-project`、`emacs-popwin`、`emacs-pyvenv`、`emacs-highlight-indent-guides`、`emacs-highlight-indentation`、`emacs-elpy`、`emacs-railscasts-theme`、`emacs-rainbow-delimiters`、`emacs-rainbow-identifiers`、`emacs-rainbow-mode`、`emacs-ryo-modal`、`emacs-valign`、`emacs-visual-fill-column`、`emacs-writeroom`、`emacs-wucuo`、`emacs-ido-completing-read+`、`emacs-ido-ubiquitous`、`emacs-yaml`、`emacs-yaml-mode`、`emacs-gitlab-ci-mode`、`emacs-gitlab-snip-helm`、`emacs-web-mode`、`emacs-templatel`、`emacs-wgrep`、`emacs-helm`、`emacs-helm-org`、`emacs-helm-swoop`、`emacs-helm-ag`、`emacs-helm-projectile`、`emacs-hexrgb`、`emacs-taskrunner`、`emacs-ivy-taskrunner`、`emacs-helm-taskrunner`、`emacs-helm-make`、`emacs-islisp-mode`、`emacs-cider`、`emacs-cider-eval-sexp-fu`、`emacs-sly`、`emacs-sly-quicklisp`、`emacs-sly-asdf`、`emacs-sly-named-readtables`、`emacs-sly-macrostep`、`emacs-sly-stepper`、`emacs-sly-package-inferred`、`emacs-lua-mode`、`emacs-ebuild-mode`、`emacs-ebuku`、`emacs-evil`、`emacs-evil-collection`、`emacs-evil-goggles`、`emacs-goggles`、`emacs-goto-chg`、`emacs-evil-owl`、`emacs-evil-paredit`、`emacs-evil-args`、`emacs-evil-escape`、`emacs-evil-exchange`、`emacs-evil-replace-with-register`、`emacs-evil-indent-plus`、`emacs-evil-text-object-python`、`emacs-evil-lion`、`emacs-evil-expat`、`emacs-evil-nerd-commenter`、`emacs-evil-visual-replace`、`emacs-evil-visualstar`、`emacs-monky`、`emacs-monroe`、`emacs-rail`、`emacs-orgalist`、`emacs-writegood-mode`、`emacs-neotree`、`emacs-org`、`emacs-org-contrib`、`emacs-org-contacts`、`emacs-org-vcard`、`emacs-org-pretty-table`、`emacs-ob-sclang`、`emacs-org-edna`、`emacs-toodoo`、`emacs-flx`、`emacs-afternoon-theme`、`emacs-cyberpunk-theme`、`emacs-dart-mode`、`emacs-danneskjold-theme`、`emacs-dream-theme`、`emacs-dracula-theme`、`emacs-auto-complete`、`emacs-autocrypt`、`emacs-nginx-mode`、`emacs-stream`、`emacs-cl-print`、`emacs-el-search`、`emacs-ht`、`emacs-log4e`、`emacs-denote`、`emacs-denote-menu`、`emacs-logos`、`emacs-tmr`、`emacs-beframe`、`emacs-gn-mode`、`emacs-drag-stuff`、`emacs-bazel`、`emacs-clue`、`emacs-gntp`、`emacs-alert`、`emacs-zones`、`emacs-mu4e-alert`、`emacs-mu4e-jump-to-list`、`emacs-url-scgi`、`emacs-mentor`、`emacs-message-view-patch`、`emacs-mu4e-patch`、`emacs-pretty-mode`、`emacs-tempel`、`emacs-tempel-collection`、`emacs-yasnippet`、`emacs-yasnippet-snippets`、`emacs-doom-snippets`、`emacs-helm-c-yasnippet`、`emacs-helm-system-packages`、`emacs-helm-org-rifle`、`emacs-dired-git-info`、`emacs-dired-toggle-sudo`、`emacs-diredfl`、`emacs-memoize`、`emacs-linum-relative`、`emacs-lin`、`emacs-idle-highlight`、`emacs-ox-twbs`、`emacs-highlight-sexp`、`emacs-highlight-stages`、`emacspeak`、`emacs-adaptive-wrap`、`emacs-diff-hl`、`emacs-diminish`、`emacs-use-package`、`emacs-leaf`、`emacs-strace-mode`、`emacs-default-encrypt`、`emacs-exotica-theme`、`emacs-extend-smime`、`emacs-htmlize`、`emacs-xmlgen`、`emacs-cdlatex`、`emacs-cnfonts`、`emacs-cal-china-x`、`emacs-boon`、`emacs-cc-mode`、`emacs-csharp-mode`、`emacs-vala-mode`、`emacs-php-mode`、`emacs-pippel`、`emacs-pos-tip`、`emacs-pyim-basedict`、`emacs-pyim`、`emacs-pinyinlib`、`emacs-reverse-im`、`emacs-cyrillic-dvorak-im`、`emacs-mini-frame`、`emacs-posframe`、`emacs-el2org`、`emacs-muse`、`emacs-mustache`、`emacs-org2web`、`emacs-meow`、`emacs-xelb`、`emacs-exwm`、`emacs-xelb-no-x-toolkit`、`emacs-exwm-no-x-toolkit`、`emacs-switch-window`、`emacs-exwm-x`、`emacs-gnugo`、`emacs-gnuplot`、`emacs-transpose-frame`、`emacs-transpose-mark`、`emacs-key-chord`、`emacs-evil-surround`、`emacs-evil-commentary`、`emacs-ansi`、`emacs-commander`、`emacs-eglot`、`emacs-eglot-x`、`emacs-jabber`、`emacs-jarchive`、`emacs-eldoc`、`emacs-eldoc-box`、`emacs-ert-runner`、`emacs-xtest`、`emacs-org-transclusion`、`emacs-disable-mouse`、`emacs-json-reformat`、`emacs-json-snatcher`、`emacs-json-mode`、`emacs-jsonrpc`、`emacs-jsonnet-mode`、`emacs-restclient`、`emacs-jq-mode`、`emacs-whitespace-cleanup-mode`、`emacs-eimp`、`emacs-dired-hacks`、`emacs-dired-sidebar`、`emacs-dirvish`、`emacs-which-key`、`emacs-which-key-posframe`、`emacs-display-wttr`、`emacs-free-keys`、`emacs-hercules`、`emacs-ws-butler`、`emacs-opencl-mode`、`emacs-openwith`、`emacs-org-edit-latex`、`emacs-emamux`、`emacs-plz`、`emacs-ement`、`emacs-rpm-spec-mode`、`emacs-lcr`、`emacs-attrap`、`emacs-git-messenger`、`emacs-gitpatch`、`emacs-git-email`、`emacs-erc-hl-nicks`、`emacs-engine-mode`、`emacs-engrave-faces`、`emacs-enh-ruby-mode`、`emacs-inheritenv`、`emacs-enlive`、`emacs-envrc`、`emacs-prop-menu`、`emacs-idris-mode`、`emacs-browse-at-remote`、`emacs-tiny`、`emacs-taxy`、`emacs-taxy-magit-section`、`emacs-emojify`、`emacs-make-it-so`、`emacs-unidecode`、`emacs-pubmed`、`emacs-websocket`、`emacs-oauth2`、`emacs-auth-source-xoauth2`、`emacs-circe`、`emacs-tracking`、`emacs-slack`、`emacs-helm-slack`、`emacs-bash-completion`、`emacs-easy-kill`、`emacs-csv-mode`、`emacs-transmission`、`emacs-polymode`、`emacs-polymode-markdown`、`emacs-poly-noweb`、`emacs-powershell`、`emacs-polymode-org`、`eless`、`emacs-evil-matchit`、`emacs-evil-smartparens`、`emacs-evil-quickscope`、`emacs-bongo`、`emacs-groovy-modes`、`emacs-jenkinsfile-mode`、`emacs-kotlin-mode`、`emacs-org-tree-slide`、`emacs-scratch-el`、`emacs-kv`、`emacs-esxml`、`emacs-nov-el`、`epipe`、`emacs-jupyter`、`emacs-hcl-mode`、`emacs-terraform-mode`、`emacs-exec-path-from-shell`、`emacs-frog-menu`、`emacs-frog-jump-buffer`、`emacs-deft`、`emacs-anzu`、`emacs-ascii-art-to-unicode`、`emacs-emmet-mode`、`emacs-ergoemacs-mode`、`emacs-password-store`、`emacs-password-store-otp`、`emacs-auth-source-pass`、`emacs-pass`、`emacs-psc-ide`、`emacs-evil-anzu`、`emacs-pg`、`emacs-finalize`、`emacs-emacsql`、`emacs-closql`、`emacs-epkg`、`emacs-elisp-slime-nav`、`emacs-dedicated`、`emacs-nnreddit`、`emacs-makey`、`emacs-outorg`、`emacs-outshine`、`emacs-frecency`、`emacs-org-recent-headings`、`emacs-org-recur`、`emacs-org-super-agenda`、`emacs-elegant-agenda-mode`、`emacs-org-make-toc`、`emacs-ts`、`emacs-circadian`、`emacs-peg`、`emacs-eldev`、`emacs-with-simulated-input`、`emacs-org-ql`、`emacs-bing-dict`、`emacs-org-auto-tangle`、`emacs-org-auto-expand`、`emacs-parsebib`、`emacs-ebib`、`emacs-biblio`、`emacs-citar`、`emacs-citar-org-roam`、`emacs-helm-bibtex`、`emacs-ewmctrl`、`emacs-erc-image`、`emacs-helm-gtags`、`emacs-list-utils`、`emacs-parsec`、`emacs-move-text`、`emacs-validate`、`emacs-rainbow-blocks`、`emacs-tree-mode`、`emacs-md4rd`、`emacs-pulseaudio-control`、`emacs-pulsar`、`emacs-datetime`、`emacs-org-mind-map`、`emacs-npm-mode`、`emacs-itail`、`emacs-loop`、`emacs-elisp-refs`、`emacs-crdt`、`emacs-crux`、`emacs-edit-server`、`emacs-m-buffer-el`、`emacs-let-alist`、`emacs-esup`、`emacs-restart-emacs`、`emacs-svg-lib`、`emacs-svg-tag-mode`、`emacs-kind-icon`、`emacs-svg-icon`、`emacs-sourcemap`、`emacs-macrostep`、`emacs-macrostep-geiser`、`emacs-parent-mode`、`emacs-lacarte`、`emacs-latex-preview-pane`、`emacs-isearch-prop`、`emacs-company-lua`、`emacs-beginend`、`emacs-mbsync`、`emacs-ibrowse`、`emacs-ibuffer-projectile`、`emacs-ibuffer-vc`、`emacs-elm-mode`、`emacs-helm-mode-manager`、`emacs-hy-mode`、`emacs-web-beautify`、`emacs-helm-shell-history`、`emacs-discover-my-major`、`emacs-org-ref`、`emacs-org-reveal`、`emacs-org-re-reveal`、`emacs-add-hooks`、`emacs-fancy-battery`、`emacs-fancy-narrow`、`emacs-hideshowvis`、`emacs-know-your-http-well`、`emacs-navi-mode`、`emacs-download-region`、`emacs-helpful`、`emacs-logview`、`emacs-suggest`、`emacs-benchmark-init`、`emacs-magit-gerrit`、`emacs-magit-org-todos-el`、`emacs-vcsh`、`emacs-f3`、`emacs-lice-el`、`emacs-academic-phrases`、`emacs-auto-yasnippet`、`emacs-highlight-numbers`、`emacs-darkroom`、`emacs-rsw-elisp`、`emacs-default-text-scale`、`emacs-fixed-pitch`、`emacs-mixed-pitch`、`emacs-visual-regexp`、`emacs-faceup`、`emacs-racket-mode`、`emacs-grep-context`、`emacs-helm-firefox`、`emacs-interactive-align`、`emacs-shift-number`、`emacs-highlight-defined`、`emacs-parinfer-mode`、`emacs-helm-eww`、`emacs-stumpwm-mode`、`emacs-irfc`、`emacs-ido-at-point`、`emacs-ido-vertical-mode`、`emacs-wordgen`、`emacs-on`、`emacs-on-screen`、`emacs-highlight-escape-sequences`、`emacs-dashboard`、`emacs-slime-company`、`emacs-sml-mode`、`emacs-eros`、`emacs-geiser-eros`、`emacs-stickyfunc-enhance`、`emacs-git-auto-commit-mode`、`emacs-scroll-on-drag`、`emacs-company-restclient`、`emacs-noflet`、`emacs-dumb-jump`、`emacs-dts-mode`、`emacs-daemons`、`emacs-isearch+`、`emacs-eshell-bookmark`、`emacs-eshell-syntax-highlighting`、`emacs-eshell-z`、`emacs-esh-autosuggest`、`emacs-desktop-environment`、`emacs-org-caldav`、`emacs-zotxt`、`emacs-evil-multiedit`、`emacs-evil-mc`、`emacs-evil-org`、`emacs-debpaste`、`emacs-xml-rpc`、`emacs-xpm`、`emacs-fish-completion`、`emacs-gif-screencast`、`emacs-google-translate`、`emacs-langtool`、`emacs-lingva`、`emacs-helm-company`、`emacs-helm-descbinds`、`emacs-helm-emms`、`emacs-helm-exwm`、`emacs-helm-flycheck`、`emacs-helm-ls-git`、`emacs-helm-mu`、`emacs-helm-pass`、`emacs-image+`、`emacs-package-lint`、`emacs-packed`、`emacs-dpd`、`emacs-picpocket`、`emacs-sxiv`、`emacs-mu4e-conversation`、`emacs-mu4e-dashboard`、`emacs-pinentry`、`emacs-so-long`、`emacs-srfi`、`emacs-srht`、`emacs-srv`、`emacs-github-review`、`emacs-deadgrep`、`emacs-focus`、`emacs-pandoc-mode`、`emacs-hlint-refactor-mode`、`emacs-ccls`、`emacs-cpreproc`、`emacs-cpreproc-openvdb`、`emacs-org-board`、`emacs-org-brain`、`emacs-recent-addresses`、`emacs-fold-dwim`、`emacs-markup-faces`、`emacs-adoc-mode`、`emacs-racer`、`emacs-rust-mode`、`emacs-rustic`、`emacs-ztree`、`emacs-heaven-and-hell`、`emacs-helm-org-contacts`、`emacs-dired-du`、`emacs-dired-preview`、`emacs-dired-rsync`、`emacs-pcre2el`、`emacs-magit-todos`、`emacs-git-annex`、`emacs-hackernews`、`emacs-tokei`、`emacs-youtube-dl`、`emacs-ytdl`、`emacs-ytel`、`emacs-ytel-show`、`emacs-yeetube`、`emacs-org-web-tools`、`emacs-blimp`、`emacs-synosaurus`、`emacs-editorconfig`、`emacs-nerd-icons`、`emacs-all-the-icons`、`emacs-all-the-icons-completion`、`emacs-wttrin`、`emacs-browse-kill-ring`、`emacs-powerline`、`emacs-spaceline`、`emacs-spaceline-next`、`emacs-column-enforce-mode`、`emacs-column-marker`、`emacs-slime-repl-ansi-color`、`emacs-helm-slime`、`emacs-helm-sly`、`emacs-gtk-look`、`emacs-ov`、`emacs-matrix-client`、`emacs-sesman`、`emacs-buttercup`、`emacs-cort`、`emacs-wordnut`、`emacs-frame-local`、`emacs-frame-purpose`、`emacs-arduino-mode`、`emacs-annalist`、`emacs-general`、`emacs-tldr`、`emacs-window-layout`、`emacs-e2wm`、`emacs-ctable`、`emacs-leetcode`、`emacs-epc`、`emacs-edbi`、`emacs-edbi-sqlite`、`emacs-nice-citation`、`emacs-nix-mode`、`emacs-libmpdel`、`emacs-mpdel`、`emacs-kodi-remote`、`emacs-navigel`、`emacs-eat`、`emacs-vterm`、`emacs-vterm-toggle`、`emacs-multi-vterm`、`emacs-simple-mpc`、`emacs-mkmcc-gnuplot-mode`、`emacs-cmake-font-lock`、`emacs-detached`、`emacs-dtache`、`emacs-dtrt-indent`、`emacs-repo`、`emacs-repology`、`emacs-alect-themes`、`emacs-google-c-style`、`emacs-redshank`、`emacs-disk-usage`、`emacs-orgit`、`emacs-amx`、`emacs-lorem-ipsum`、`emacs-lisp-extra-font-lock`、`emacs-docker-tramp`、`emacs-docker`、`emacs-dockerfile-mode`、`emacs-lsp-mode`、`emacs-lsp-treemacs`、`emacs-dap-mode`、`emacs-bfuture`、`emacs-pfuture`、`emacs-treemacs`、`emacs-treemacs-extra`、`emacs-libyaml`、`emacs-lsp-java`、`emacs-lsp-metals`、`emacs-lsp-ui`、`emacs-lsp-lua-emmy`、`emacs-lsp-ivy`、`emacs-helm-lsp`、`emacs-helm-notmuch`、`emacs-notmuch-indicator`、`emacs-notmuch-maildir`、`emacs-elmacro`、`emacs-transient`、`emacs-forge`、`emacs-matcha`、`emacs-undo-propose-el`、`emacs-elisp-docstring-mode`、`emacs-vimrc-mode`、`emacs-flycheck-elm`、`emacs-flycheck-haskell`、`emacs-js2-refactor-el`、`emacs-jsdoc`、`emacs-prettier`、`emacs-fish-mode`、`emacs-eshell-up`、`emacs-springboard`、`emacs-tco-el`、`emacs-equake`、`emacs-vdiff`、`emacs-vdiff-magit`、`emacs-all-the-icons-dired`、`emacs-all-the-icons-ibuffer`、`emacs-exwm-edit`、`emacs-exwm-modeline`、`emacs-ert-async`、`emacs-prodigy`、`emacs-prodigy-el`、`emacs-web-server`、`emacs-markdown-preview-mode`、`emacs-dotenv-mode`、`emacs-add-node-modules-path`、`emacs-flow-minor-mode`、`emacs-rjsx-mode`、`emacs-origami-el`、`emacs-peep-dired`、`emacs-counsel-etags`、`emacs-ivy-clipmenu`、`emacs-org-download`、`emacs-org-drill-table`、`emacs-org-dynamic-agenda`、`emacs-org-dynamic-agenda-ql`、`emacs-dash-docs`、`emacs-helm-dash`、`emacs-counsel-dash`、`emacs-devdocs`、`emacs-cascading-dir-locals`、`emacs-calibredb`、`emacs-el-patch`、`emacs-info-plus`、`emacs-eval-in-repl`、`emacs-eval-in-repl-cider`、`emacs-eval-in-repl-elm`、`emacs-eval-in-repl-erlang`、`emacs-eval-in-repl-geiser`、`emacs-eval-in-repl-hy`、`emacs-eval-in-repl-ielm`、`emacs-eval-in-repl-iex`、`emacs-eval-in-repl-javascript`、`emacs-eval-in-repl-lua`、`emacs-eval-in-repl-ocaml`、`emacs-eval-in-repl-prolog`、`emacs-eval-in-repl-python`、`emacs-eval-in-repl-racket`、`emacs-eval-in-repl-ruby`、`emacs-eval-in-repl-scheme`、`emacs-eval-in-repl-shell`、`emacs-eval-in-repl-slime`、`emacs-eval-in-repl-sly`、`emacs-eval-in-repl-sml`、`emacs-ob-elm`、`emacs-org-babel-eval-in-repl`、`emacs-eval-sexp-fu-el`、`emacs-counsel-tramp`、`emacs-tramp`、`emacs-tramp-auto-auth`、`emacs-eacl`、`emacs-semantic-refactor`、`emacs-nhexl-mode`、`emacs-helm-wikipedia`、`emacs-webfeeder`、`emacs-evil-numbers`、`emacs-janpath-evil-numbers`、`emacs-rotate-text`、`emacs-ediprolog`、`emacs-evil-cleverparens`、`emacs-ntlm`、`emacs-nadvice`、`emacs-url-http-oauth`、`emacs-url-http-ntlm`、`emacs-soap-client`、`emacs-fsm`、`emacs-excorporate`、`emacs-evil-traces`、`emacs-evil-tmux-navigator`、`emacs-everywhere`、`emacs-xclip`、`emacs-xterm-color`、`emacs-org-noter`、`emacs-org-redmine`、`emacs-multi-term`、`emacs-elpher`、`emacs-gemini`、`emacs-zerodark-theme`、`emacs-gnus-alias`、`emacs-ox-epub`、`emacs-ox-gemini`、`emacs-ox-haunt`、`emacs-ox-hugo`、`emacs-ox-pandoc`、`emacs-ox-reveal`、`emacs-ox-rss`、`emacs-ox-html-stable-ids`、`emacs-wc-mode`、`emacs-mastodon`、`emacs-ebdb`、`emacs-ebdb-i18n-chn`、`emacs-refactor`、`emacs-flyspell-correct`、`emacs-spell-fu`、`emacs-org-emms`、`emacs-org-jira`、`emacs-slime-volleyball`、`emacs-syslog-mode`、`emacs-systemd-mode`、`emacs-ssh-config-mode`、`emacs-ssh-agency`、`emacs-super-save`、`emacs-tao-theme`、`emacs-almost-mono-themes`、`emacs-quasi-monochrome`、`emacs-doom-themes`、`emacs-modus-themes`、`emacs-punpun-theme`、`emacs-spacemacs-theme`、`emacs-starlit-theme`、`emacs-elixir-mode`、`emacs-dimmer`、`emacs-minibuffer-line`、`emacs-minimap`、`emacs-eshell-prompt-extras`、`emacs-eshell-did-you-mean`、`emacs-unfill`、`emacs-windower`、`emacs-framemove`、`emacs-flycheck-cpplint`、`emacs-highlight-doxygen`、`emacs-helm-fish-completion`、`emacs-helm-themes`、`emacs-helm-switch-to-repl`、`emacs-telega-server`、`emacs-telega`、`emacs-telega-contrib`、`emacs-doom-modeline`、`emacs-mood-line`、`emacs-simple-modeline`、`emacs-frames-only-mode`、`emacs-modalka`、`emacs-shrink-path`、`emacs-org-present`、`emacs-fullframe`、`emacs-eshell-toggle`、`emacs-repl-toggle`、`emacs-rime`、`emacs-liberime`、`emacs-bison-mode`、`emacs-blackout`、`emacs-ivy-omni-org`、`emacs-ivy-posframe`、`emacs-shackle`、`emacs-showtip`、`emacs-sdcv`、`emacs-helm-lacarte`、`emacs-esh-help`、`emacs-isearch-dabbrev`、`emacs-helm-linux-disks`、`emacs-psession`、`emacs-parseedn`、`emacs-parseclj`、`emacs-hide-mode-line`、`emacs-helm-cider`、`emacs-edn`、`emacs-ednc`、`emacs-helm-clojuredocs`、`emacs-helm-selector`、`emacs-helm-wordnut`、`emacs-helm-xref`、`emacs-metal-mercury-mode`、`emacs-boxquote`、`emacs-buffer-env`、`emacs-buffer-move`、`emacs-company-ebdb`、`emacs-mwim`、`emacs-delight`、`emacs-unkillable-scratch`、`emacs-switch-buffer-functions`、`emacs-erc-scrolltoplace`、`emacs-dmenu`、`emacs-no-littering`、`emacs-meson-mode`、`emacs-message-x`、`emacs-glsl-mode`、`emacs-gnus-harvest`、`emacs-auto-dictionary-mode`、`emacs-persist`、`emacs-persistent-scratch`、`emacs-company-emoji`、`emacs-exiftool`、`emacs-password-generator`、`emacs-qrencode`、`emacs-csv`、`emacs-org-journal`、`emacs-org-static-blog`、`emacs-ddskk`、`emacs-ddskk-nicola`、`emacs-tamil99`、`emacs-objed`、`emacs-haskell-snippets`、`emacs-orca`、`emacs-org-roam`、`emacs-org-roam-bibtex`、`emacs-org-generate`、`emacs-uml-mode`、`emacs-ukrainian-holidays`、`emacs-trashed`、`emacs-placeholder`、`emacs-pddl-mode`、`emacs-plantuml-mode`、`emacs-execline`、`emacs-pcmpl-args`、`emacs-shell-command+`、`emacs-shell-pop`、`emacs-tshell`、`emacs-extmap`、`emacs-csound-mode`、`emacs-multi`、`emacs-highlight`、`emacs-org-webring`、`emacs-orglink`、`emacs-scpaste`、`emacs-company-reftex`、`emacs-company-org-block`、`emacs-html-to-hiccup`、`emacs-iter2`、`emacs-bind-map`、`emacs-spaceleader`、`emacs-spamfilter-el`、`emacs-promise`、`emacs-async-await`、`emacs-rocket-chat`、`emacs-lojban`、`emacs-xonsh-mode`、`emacs-monokai-theme`、`emacs-nord-theme`、`emacs-weyland-yutani-theme`、`emacs-janet-mode`、`emacs-inf-janet`、`emacs-map`、`emacs-xref`、`emacs-burly`、`emacs-smart-hungry-delete`、`emacs-seriestracker`、`emacs-webpaste`、`emacs-keystore-mode`、`emacs-ivy-avy`、`emacs-vertico`、`emacs-wisp-mode`、`emacs-ivy-hydra`、`emacs-cwl-mode`、`emacs-dictionary`、`emacs-multitran`、`emacs-lexic`、`emacs-blacken`、`emacs-code-cells`、`emacs-ein`、`emacs-kibit-helper`、`emacs-mint-mode`、`emacs-seeing-is-believing`、`emacs-discover`、`emacs-nasm-mode`、`emacs-riscv-mode`、`emacs-validate-html`、`emacs-volatile-highlights`、`emacs-global-tags`、`emacs-citre`、`emacs-seq`、`emacs-setup`、`emacs-tomelr`、`emacs-ed-mode`、`emacs-alsamixer-el`、`emacs-fennel-mode`、`emacs-org-modern`、`emacs-pyimport`、`emacs-straight-el`、`emacs-osm`、`emacs-corfu-terminal`、`emacs-corfu-doc-terminal`、`emacs-popon`、`emacs-consult-lsp`、`emacs-purs-mode`、`emacs-pdb-capf`、`emacs-bitbake-modes`、`emacs-vundo`、`emacs-hare-mode`、`emacs-org-cliplink`、`emacs-org-wild-notifier`、`emacs-flymake-mypy`、`emacs-mpv`、`emacs-apel-lb`、`emacs-flim-lb`、`emacs-semi-epg`、`emacs-wanderlust`、`emacs-waveform`、`emacs-project-x`、`emacs-poke-mode`、`emacs-vcard-mode`、`emacs-vertico-posframe`、`emacs-transient-posframe`、`emacs-tintin-mode`、`emacs-x509-mode`、`emacs-totp`

</details>

<details>
<summary><code>(engineering)</code>（85 件）</summary>

`librecad`、`geda-gaf`、`lepton-eda`、`librnd`、`pcb`、`pcb-rnd`、`fastcap`、`fasthenry`、`fritzing`、`fritzing-parts`、`qelectrotech`、`gerbv`、`translate2geda`、`libfive`、`inspekt3d`、`kicad`、`kicad-doc`、`kicad-symbols`、`kicad-footprints`、`kicad-packages3d`、`kicad-templates`、`librseq`、`linsmith`、`valeronoi`、`volk`、`libredwg`、`minicom`、`sterm`、`libmodbus`、`harminv`、`guile-libctl`、`mpb`、`meep`、`adms`、`audmes`、`capstone`、`python-capstone`、`python-esptool-3.0`、`radare2`、`radare2`、`asco`、`libngspice`、`ngspice`、`xyce-serial`、`xyce-parallel`、`freehdl`、`librepcb`、`gpx`、`gnucap`、`radare2-for-cutter`、`cutter`、`lib3mf`、`python-pyvisa`、`python-scikit-rf`、`openscad`、`emacs-scad-mode`、`libmedfile`、`cgns`、`libarea`、`libspnav`、`openctm`、`lib3ds`、`meshlab`、`poke`、`emacs-poke`、`pcb2gcode`、`solvespace`、`syscall-intercept`、`xfoil`、`libigl`、`prusa-slicer`、`wireviz`、`libarcus`、`cura-engine`、`cura-binary-data`、`uranium`、`libnest2d-for-cura`、`python-pynest2d`、`libcharon`、`libsavitar`、`cura`、`xschem`、`candle`、`rizin`、`python-asyncua`

</details>

<details>
<summary><code>(fcitx5)</code>（13 件）</summary>

`xcb-imdkit`、`fcitx5`、`fcitx5-lua`、`libime`、`fcitx5-gtk`、`fcitx5-gtk4`、`fcitx5-qt`、`fcitx5-anthy`、`fcitx5-chinese-addons`、`fcitx5-configtool`、`fcitx5-material-color-theme`、`fcitx5-rime`、`fcitx5-skk`

</details>

<details>
<summary><code>(howdy)</code>（3 件）</summary>

`inih`、`howdy-dlib-data`、`howdy`

</details>

<details>
<summary><code>(kde)</code>（5 件）</summary>

`kio-5/fixed`、`kinit-bootstrap/fixed`、`kdbusaddons-5/fixed`、`krita/fixed`、`kio-5-no-tests`

</details>

<details>
<summary><code>(loko)</code>（1 件）</summary>

`loko-scheme`

</details>

<details>
<summary><code>(myemacspack)</code>（3 件）</summary>

`emacs-japanese-holiday`、`emacs-teco`、`emacs-doom-modeline-exwm`

</details>

<details>
<summary><code>(polkit-ck)</code>（3 件）</summary>

`consolekit2`、`polkit/ck`、`polkit-gnome/ck`

</details>

<details>
<summary><code>(scheme)</code>（23 件）</summary>

`mit-scheme`、`bigloo`、`hop`、`scheme48`、`scheme48-prescheme`、`gambit-c`、`chibi-scheme`、`sicp`、`scheme48-rx`、`slib`、`scm`、`tinyscheme`、`stalin`、`s9fes`、`femtolisp`、`gauche`、`sbcl-airship-scheme`、`cl-airship-scheme`、`gerbil`、`emacs-gerbil-mode`、`stklos`、`otus-lisp`、`cyclone-scheme`

</details>

<details>
<summary><code>(shirudo)</code>（2 件）</summary>

`shirudo`、`shirudo-target`

</details>

<details>
<summary><code>(shirudo-deps)</code>（5 件）</summary>

`tpm2-tss-4`、`zlib-static-pic`、`elfutils-static-pic`、`luajit-static-pic`、`curl-static-openssl`

</details>

<details>
<summary><code>(shirudo-system)</code>（0 件）</summary>

パッケージ定義はありません。`shirudo-operator-service-type` などのサービス定義を提供します。

</details>

## ライセンス

各ファイルの冒頭に記載された著作権表示とライセンスに従います。
