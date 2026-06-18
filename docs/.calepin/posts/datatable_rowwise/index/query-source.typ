#import "/.calepin/calepin.typ" as calepin_runtime
#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Rowwise operations with data.table], author: "Vincent Arel-Bundock")
#metadata((title: "Rowwise operations with data.table", author: "Vincent Arel-Bundock", date: "2020-08-23", kind: "post", hidden: true)) <website-metadata>
#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\nnoalign <- function(x) {\n    x <- tinytable::theme_tinytable(x)\n    fn <- function(table) {\n        if (table@output != \"typst\") {\n            return(table)\n        }\n        tab <- unlist(strsplit(table@table_string, \"\\\\n\"))\n        idx <- grepl(\"^\\\\s*#align\\\\(center, \\\\[\\\\s*$|^\\\\s*\\\\]\\\\) // end align\\\\s*$\", tab)\n        table@table_string <- paste(tab[!idx], collapse = \"\\n\")\n        return(table)\n    }\n    x <- tinytable::style_tt(x, finalize = fn)\n    return(x)\n}\noptions(tinytable_tt_theme = noalign)\n", block: true, lang: "r"))

= Rowwise operations with data.table
This notebook illustrates how one can apply a function to every
#emph[row] of a dataset using the `data.table` package. I begin with a
trivial example, and continue with a slightly less trivial one.

= Trivial example
<trivial-example>
Say you want to apply this function:

#calepin_runtime.chunk_from_raw_plain("r", raw("f <- function(x, y) {\n  if (x > y) {\n    return(x)\n  } else {\n    return(y)\n  }\n}\n", block: true, lang: "r"))

to every row of this dataset:

#calepin_runtime.chunk_from_raw_plain("r", raw("library(data.table)\nset.seed(6913)\n\ndat <- data.table(x = sample(1:10, 4), \n                  y = sample(1:10, 4))\ndat\n", block: true, lang: "r"))

Since `f()` is not #emph[vectorized], you can't simply pass the `x` and
`y` vectors to `f()`. This would produce a warning and the #emph[wrong]
answer:

#calepin_runtime.chunk_from_raw_plain("r", raw("#dat[, z := f(x, y)][]\n", block: true, lang: "r"))

Instead, we will explore 2 alternatives for #emph[rowwise] operations in
#emph[data.table], using the `by` argument or `Map` function. In the
end, our code will look like this:

#calepin_runtime.chunk_from_raw_plain("r", raw("dat[, z1 := f(x, y), by=1:nrow(dat)]\ndat[, z2 := Map(f, x, y)]\ndat\n", block: true, lang: "r"))

In the code above, `by=1:nrow(dat)` tells #emph[data.table] that it
should treat every row as a distinct group, and that it should apply the
`f` function to each of those groups separately. The `Map` function
(from base `R`) applies an element-wise operation to the "x" and "y"
vectors, and returns a list.

To understand how these two strategies work, we will now consider a
slightly more complicated (but still rather trivial) example.

= Task description
<task-description>
Consider this data generating process:

$ y = 1 dot.op x + epsilon $
$ z = beta_(x z) dot.op x + beta_(y z) dot.op y + nu\, $

where $epsilon\,nu\,x tilde.op upright("Normal")\(0\,1\)$. To assess the
effect of $x$ on $y$, we can estimate a linear regression model with $y$
as dependent variable and $x$ as regressor. In `R`, we could type
`lm(y~x)`. However, if we estimate a more complex model with #emph[z] as
control variable, `lm(y ~ x + z)`, our estimates are likely to be
biased, because #emph[z] is "post-treatment" with respect to #emph[x].
In DAG-world, they call this "collider bias".

#calepin_runtime.chunk_from_raw_plain("r", raw("#| echo: false\n#| message: false\n#| warning: false\n#| fig-width: 50%\nlibrary(ggdag)\ndag<- dagify(y ~ x,\n             z ~ x + y,\n             exposure = \"x\",\n             outcome = \"y\")\nggdag(dag)+theme_dag()\n", block: true, lang: "r"))

Our task will be to estimate the magnitude of this collider bias for
different values of $beta_(y z)$ and $beta_(x z)$ using rowwise
operations in `data.table`.

= A partial solution
<a-partial-solution>
First, we define a function to simulate datasets which conform to the
data generating process described above:

#calepin_runtime.chunk_from_raw_plain("r", raw("simulation <- function(b_zx, b_zy) {\n  N <- 100                                   # 100 observations\n  x <- rnorm(N)                              # x has no ancestors\n  y <- 1 * x + rnorm(N)                      # x causes y\n  z <- b_zx * x + b_zy * y + rnorm(N)        # x and y cause z\n  out <- list(\"Biased\"=coef(lm(y~x+z))[\"x\"], # collider bias\n              \"Unbiased\"=coef(lm(y~x))[\"x\"]) # unbiased model\n  out\n}\n", block: true, lang: "r"))

Note that this function returns two "x" coefficients in a #emph[list].
This is important because `data.table` treats elements of lists as
distinct #emph[columns]. This ensures that our final output will a
dataset with a column called "Biased" and a column called "Unbiased".

We want to assess the performance of both models for every combination
of `b_xz` and `b_yz` in {-1, 0, 1}, and we want to replicate our
experiment 100 times. To achieve this, we use the `CJ` function to
create a dataset with every combination of `b_xz`, `b_yz`, and a
`replication` index:

#calepin_runtime.chunk_from_raw_plain("r", raw("params <- CJ(replication = 1:100,\n             b_xz = -1:1,\n             b_yz = -1:1)\ndim(params)\ntail(params)\n", block: true, lang: "r"))

The `simulation` function is not #emph[vectorized], which means that it
only accepts 2 numerical values as arguments; we can't simply give it
the full vectors of parameters in `params`. We need to apply the
`simulation` function #emph[rowwise], that is, to every row of the
dataset. To achieve this, we use `data.table`'s `by` argument.
Typically, `by` is used to apply an operation to a "group" or "subset"
of the data. Here, we assign each row to its own group:

#calepin_runtime.chunk_from_raw_plain("r", raw("results <- params[, simulation(b_xz, b_yz), by=1:nrow(params)]\nhead(results)\n", block: true, lang: "r"))

Great! Now we know that the unbiased estimate for row 1 is equal to
`r results$Biased[1]`, and that the unbiased estimate for row 1 is equal
to `r results$Unbiased[1]`. The problem, of course, is that "row 1" is
not very informative. We lost relevant information about the values of
`b_yz` and `b_xz` on every row.

= A better solution
<a-better-solution>
A better way to leverage the `by` argument would be:

#calepin_runtime.chunk_from_raw_plain("r", raw("results <- params[, simulation(b_xz, b_yz), by=list(replication, b_xz, b_yz)]\nhead(results)\n", block: true, lang: "r"))

Now we can find the mean biased and unbiased estimates using normal
#emph[data.table] operations:

#calepin_runtime.chunk_from_raw_plain("r", raw("results[, list(Biased=mean(Biased), Unbiased=mean(Unbiased)), by=list(b_xz, b_yz)][]\n", block: true, lang: "r"))

Recall that the true value of the coefficient is 1. There appears to be
no collider bias (a) x does not cause z, (b) y does not cause z, or (b)
the effects of x and y on z exactly offset each other (-1 and 1).

\(These are weird edge cases. Don't condition on colliders!)

= A useful alternative
<a-useful-alternative>
An alternative approach is to use the `Map` function from base `R`. The
`Map(simulate, x, y)` call produces a list where element 1 is
`simulate(x[1], y[1])`, element 2 is `simulate(x[2], y[2])`, etc. This
list can be used as
#link("http://arelbundock.com/blog/2020-08-17-nesting-datatable.html")[a list-column in a "nesting" / "unnesting" programming pattern]:

#calepin_runtime.chunk_from_raw_plain("r", raw("params[, coefs := Map(simulation, b_xz, b_yz)]\nhead(params)\n", block: true, lang: "r"))

Notice that each entry in the `coefs` column is itself a list of
coefficients. We can "unnest" that list:

#calepin_runtime.chunk_from_raw_plain("r", raw("params[, coefs[[1]], by=list(replication, b_xz, b_yz)]\n", block: true, lang: "r"))

= Benchmarking
<benchmarking>
To optimize efficiency, the first thing to consider is whether you
#emph[actually] need to apply a function to every row. In general, this
is a very expensive operation, and you are better off using a vectorized
approach.

In most rowwise applications, the computational difference between the
two approaches outlined above is likely to dwarfed by the cost of
computation #emph[inside] the function you apply rowwise. My advice is
to just use the approach you think is easier to read and understand.

#calepin_runtime.chunk_from_raw_plain("r", raw("library(microbenchmark)\n\nparams <- CJ(replication = 1:100,\n                         b_xz = -1:1,\n                         b_yz = -1:1)\n\nf_map <- function() {\n  out <- params[, coefs := Map(simulation, b_xz, b_yz)]\n  out <- out[, coefs[[1]], by=list(b_xz, b_yz)]\n  out\n}\n\nf_by <- function() {\n  out <- params[, simulation(b_xz, b_yz), by=list(replication, b_xz, b_yz)]\n  out\n}\n\nmicrobenchmark(f_map(), f_by(), times=3)\n", block: true, lang: "r"))
