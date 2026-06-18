#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Consistent figures in Quarto], author: "Vincent Arel-Bundock")
#metadata((title: "Consistent figures in Quarto", author: "Vincent Arel-Bundock", date: "2024-07-23", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Consistent figures in Quarto
I've been struggling to correctly size my `ggplot2` or `base` plots in
Quarto documents. The main problem I encounter is that when I change the
width or size of a figure, the text in figures also changes in size,
which makes the document look very inconsistent.

This post documents
#link("https://r4ds.had.co.nz/graphics-for-communication.html#figure-sizing")[the (awesome) solution]
I stumbled upon and settled on. There is no explanation, just a series
of steps. For discussion, see the links at the bottom of the post.

= Step 1: Defaults
<step-1-defaults>
Set reasonable document-wide defaults:

#calepin_runtime.chunk_from_raw_plain("r", raw("#| eval: false\nknitr::opts_chunk$set(\n    out.width = \"70%\", # enough room to breath\n    fig.width = 6,     # reasonable size\n    fig.asp = 0.618,   # golden ratio\n    fig.align = \"center\" # mostly what I want\n)\n", block: true, lang: "r"))

= Step 2: Aspect ratio
<step-2-aspect-ratio>
For each figure, adjust the `fig-asp` code chunk as appropriate. For
example:

#raw("{verbatim} ```r #| fig-device-aspect: .7 plot(hp ~ mpg, data = mtcars) ```")

`fig-asp` is a "free" parameter. You can adjust it as you please without
a second thought.

= Step 3: Width
<step-3-width>
Finally, set the width of your figure. This is a two step process:

+ Set `out-width`
+ Set `fig-width` based on the value of `out-width`

First, you decide what percentage of the horizontal space you want the
figure to take. This is defined in terms of percentage by the
`out-width` chunk option.

Second, use the `out2fig()` calculator to figure out what value of
`fig-width` to select:

#calepin_runtime.chunk_from_raw_plain("r", raw("out2fig = function(out.width, out.width.default = 0.7, fig.width.default = 6) {\n    fig.width.default * out.width / out.width.default \n}\n", block: true, lang: "r"))

For example, if you use the same defaults as me and want a figure to
take up 95% of horizontal space in your document, set the `fig-width`
chunk option to:

#calepin_runtime.chunk_from_raw_plain("r", raw("out2fig(0.95)\n", block: true, lang: "r"))

#raw("{verbatim} ```r #| fig-device-aspect: .7 #| fig-width: 95% #| fig-device-width: 8.142857 plot(hp ~ mpg, data = mtcars) ```")

= References
<references>
- #link("https://r4ds.had.co.nz/graphics-for-communication.html#figure-sizing")[Figure sizing in R for Data Science]
- #link("https://www.tidyverse.org/blog/2020/08/taking-control-of-plot-scaling/")[Taking control of plot scaling]
