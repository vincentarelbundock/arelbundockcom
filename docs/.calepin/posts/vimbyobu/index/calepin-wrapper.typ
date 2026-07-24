#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "0523227087e91ee9-1349cde127705c16"
#let _calepin-verify-generation() = {
  let path = sys.inputs.at("calepin-results", default: none)
  if path != none and path != "" {
    let actual = json(path).at("generation", default: "")
    if actual != _calepin-expected-generation {
      panic("Calepin results changed while this render was starting; Typst will retry with the completed build")
    }
  }
}
#_calepin-verify-generation()



#let _raw-chunk-langs = ("python", "r", "mermaid", "dot", "tikz", "d2", "sh")
#show raw.where(block: true, lang: "typ", theme: auto): it => _without-raw-chunk-transforms(() => _html-themed-raw-block(it))
#show raw.where(block: true, lang: "typst", theme: auto): it => _without-raw-chunk-transforms(() => _html-themed-raw-block(it))
#show raw.where(block: true, lang: "python", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("python", it) }
#show raw.where(block: true, lang: "r", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("r", it) }
#show raw.where(block: true, lang: "mermaid", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("mermaid", it) }
#show raw.where(block: true, lang: "dot", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("dot", it) }
#show raw.where(block: true, lang: "tikz", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("tikz", it) }
#show raw.where(block: true, lang: "d2", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("d2", it) }
#show raw.where(block: true, lang: "sh", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("sh", it) }

#show raw.where(block: true, theme: auto): it => {
  if _is-query() {
    it
  } else if _disable-raw-chunk-transforms.get() {
    _html-themed-raw-block(it)
  } else if it.has("lang") and it.lang != none and _raw-chunk-langs.contains(it.lang) and _fenced-chunks-runs(
    it.lang,
    _resolve-options(it.lang, _call-defaults).at("fenced-chunks"),
  ) {
    chunk_from_raw_plain(it.lang, it)
  } else {
    _html-themed-raw-block(it)
  }
}

#show heading: it => {
  if _is-html() and "label" in it.fields() {
    std.html.elem("calepin-heading-anchor", attrs: (data-id: str(it.label)))
  }
  it
}

// Notebook theme
#import "/.calepin/calepin.typ": _html-themed-raw-block, _is-query, chunk_from_raw_plain
#import "/.calepin/calepin.typ" as calepin
#import "@preview/marginalia:0.3.1" as marginalia

#let _superscript-numbering(pattern, ..i) = super(numbering(pattern, ..i))

// Place margin elements with marginalia in paged output. Page geometry stays
// under author control; add `marginalia.setup` in the document or a local theme
// when you want to reserve margin space.
#calepin.elements.set-margin-impl(
  note: (body, numbering: auto, side: auto) => {
    let note-numbering = if numbering == auto { "1" } else { numbering }
    let marker-numbering = if type(note-numbering) == str {
      (..i) => _superscript-numbering(note-numbering, ..i)
    } else if type(note-numbering) == function {
      (..i) => super(note-numbering(..i))
    } else {
      note-numbering
    }
    let args = (numbering: marker-numbering)
    if marker-numbering != none {
      args.insert("anchor-numbering", marker-numbering)
    }
    if side != auto { args.insert("side", side) }
    marginalia.note(body, ..args)
  },
  figure: (body, caption: none, side: auto) => {
    let args = (:)
    if side != auto { args.insert("side", side) }
    marginalia.notefigure(body, caption: caption, ..args)
  },
)

// Body text size, captured below at document-body level. Code blocks are sized
// relative to this rather than to `1em`, which would compound: a literal
// ```typ block is rendered by replacing its source `raw` element, so it renders
// inside Typst's already-reduced raw text context, whereas executed chunks are
// emitted as ordinary calls at body size. Anchoring to the captured body size
// gives both paths a single, matching reduction instead of shrinking twice.
#let _calepin-body-size = std.state("calepin-body-size", 11pt)

#show raw.where(block: true): it => {
  if it.theme != auto {
    context {
      set text(size: _calepin-body-size.get() * 0.8)
      it
    }
  } else if it.lang != none and (_is-query() or _raw-chunk-langs.contains(it.lang)) and _fenced-chunks-runs(
    it.lang,
    _resolve-options(it.lang, _call-defaults).at("fenced-chunks"),
  ) {
    chunk_from_raw_plain(it.lang, it)
  } else {
    _html-themed-raw-block(it)
  }
}

#context _calepin-body-size.update(text.size)

#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Analyzing data in the terminal with vim and byobu], author: "Vincent Arel-Bundock")
#metadata((title: "Analyzing data in the terminal with vim and byobu", author: "Vincent Arel-Bundock", date: "2021-09-05", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Analyzing data in the terminal with vim and byobu
This post describes how I conduct interactive data analysis from the
terminal using `vim` and `byobu`. Check out this YouTube video to see
the setup in action:

#link("https://www.youtube.com/embed/sfaEdAT_6Gw")[Embedded video]

My setup was designed to meet 5 objectives. First, I want to use the
`vim` editor with all my usual plugins, shortcuts, snippets, etc.
Second, I need access to standard IDE features like code completion,
inline documentation, auto-indentation, etc. Third, I'd like the ability
to split my terminal in side-by-side "panes," where I can display code
and/or run programs like `R`, `Stata`, `python` or `Julia`. Fourth, I
need to quickly send code from pane to pane, in order to conduct
interactive statistical analyses. Fifth, I want my setup to work on all
(modern) operating systems and with any statistical language that allows
interactive analysis (e.g., `R`, `python`, `Stata`, `Julia`).

I use two principal tools to achieve these objvectives:

+ #link("https://neovim.io/")[`neovim`] (but the same setup would work
  with standard `vim`).
+ #link("https://www.byobu.org/")[`byobu`]: A terminal multiplexer which
  allows me to split a single terminal into several "panes" where I can
  run different programs side-by-side. `byobu` is a simple but
  convenient configuration layer built around
  #link("https://github.com/tmux/tmux/wiki")[`tmux`.]

After 15+ years of Linux and OSX, I (half-willingly) switched to a
Windows 10 machine. For all of my "serious" work on this new computer, I
use the
#link("https://en.wikipedia.org/wiki/Windows_Subsystem_for_Linux")[Windows Subsystem Linux]
to run a full linux distribution (Ubuntu) inside my Windows OS. There
are a ton of tutorials on the web on setting up WSL2. Here, I assume
that Windows users have installed a WSL2 distribution, opened a terminal
emulator like
#link("https://github.com/microsoft/terminal")[Windows Terminal] or
#link("https://github.com/alacritty/alacritty")[`alacritty`], and
executed `wsl.exe`.

To begin configuration, let's install the programs we need:

#calepin_runtime.chunk_from_raw_plain("sh", raw("#| eval: false\nsudo apt install nvim byobu\n", block: true, lang: "sh"))

Then, we install a few `vim` plugins. To do this, I use
#link("https://github.com/junegunn/vim-plug")[`vim-plug`], which
requires me to call `:PlugInstall` from inside `vim`, after placing the
following instructions in my configuration file:

#calepin_runtime.chunk_from_raw_plain("sh", raw("#| eval: false\ncall plug#begin('$HOME/.config/nvim/plugged')\nPlug 'neovim/nvim-lspconfig'     \" neovim-specific\nPlug 'nvim-lua/completion-nvim'\nPlug 'tpope/vim-tbone'           \" tmux interaction\nPlug 'jpalardy/vim-slime'\ncall plug#end()\n", block: true, lang: "sh"))

The `nvim-lspconfig` and `completion-nvim` plugins are optional, and
only needed if you want code completition, linting, and other IDE
features. These plugins only work for `neovim`, but strong alternatives
like `coc` are available for `vim`. To activate code completition, I
insert this code in my `vim` configuration file:

#calepin_runtime.chunk_from_raw_plain("sh", raw("#| eval: false\nlua << EOF\nrequire'lspconfig'.r_language_server.setup{\n  on_attach=require'completion'.on_attach\n}\nEOF\n", block: true, lang: "sh"))

I also need to install the `lspserver` package for `R`. In an `R`
session, type:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\ninstall.packages(\"languageserver\")\n", block: true, lang: "r"))

The #link("https://github.com/tpope/vim-tbone")[`vim-tbone`] plugin
allows us to send commands to `byobu` (via `tmux`), such as split a
window into several panes, open an `R` session, close panes, etc. This
plugin also allows us to send text to different panes, but as far as I
can tell, it can only do so line-by-line, and not based on a visual
selection. For this reason, I use
#link("https://github.com/jpalardy/vim-slime")[`vim-slime`] to send code
from my `R` script to the `R` instance which runs the code.

Since `byobu` is a thin configuration wrapper around `tmux`, we need to
tell `vim-slime` that it will interact with a `tmux` multiplexer. The
second line of the code below saves me a few keystrokes the first time I
execute a command with `vim-slime`:

#calepin_runtime.chunk_from_raw_plain("sh", raw("#| eval: false\nlet g:slime_target = \"tmux\"\nlet g:slime_default_config = {\"socket_name\": \"default\", \"target_pane\": \":.1\"}\n", block: true, lang: "sh"))

Then, I define "comma" as my `vim` mapleader, I disable the default
`vim-slime` keybindings, and I set my own. Typing `C-k` will send the
paragraph under the cursor or the visual selection to the other pane.
`Space` will send the current line to the other pane. Key sequences like
`,t2` tell `vim-slime` which of the window panes my code should be sent
to. The sequence `,tr` will create ask `byobu` (via `tmux`) to open new
terminal in a vertical split, and to launch a new instance of `R` in
that terminal.

#calepin_runtime.chunk_from_raw_plain("sh", raw("#| eval: false\nlet mapleader = \",\"     \n\n\" vim-slime\nlet g:slime_no_mappings = 1\nxmap <C-k> <Plug>SlimeRegionSend\nnmap <C-k> <Plug>SlimeParagraphSend\nnmap <Space> <Plug>SlimeLineSend<CR>\nnmap ,t1 :let b:slime_config[\"target_pane\"] = \":.1\"<CR>\nnmap ,t2 :let b:slime_config[\"target_pane\"] = \":.2\"<CR>\nnmap ,t3 :let b:slime_config[\"target_pane\"] = \":.3\"<CR>\nnmap ,t4 :let b:slime_config[\"target_pane\"] = \":.4\"<CR>\nnmap ,t5 :let b:slime_config[\"target_pane\"] = \":.5\"<CR>\n\n\" vim-tbone\nnmap ,tr :Tmux split-window -dh 'R'<CR>\n", block: true, lang: "sh"))

Finally, to start the actual data analysis I launch `byobu`, open an
`.R` script, and launch an `R` instance in a split window:

#calepin_runtime.chunk_from_raw_plain("sh", raw("#| eval: false\nbyobu\nvim tmp.R\n,tr\n", block: true, lang: "sh"))

To take a line of `R` code from my script and execute it in the `R`
instance, I press space bar (in `vim` normal mode). To send a paragraph
or a selected region, I type `Ctrl-k`.

The first time I try to send `R` code from my script to the terminal,
`byobu` will ask me to confirm which pane I want to use. The default is
usually "correct", so I just type `Enter`.

That's it, we're done!
