#import "/.calepin/query-html.typ" as html

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Prior Predictive Checks with `marginaleffects` and `brms`], author: "Vincent Arel-Bundock")
#metadata((title: "Prior Predictive Checks with `marginaleffects` and `brms`", author: "Vincent Arel-Bundock", date: "2023-05-01", kind: "post", hidden: true)) <website-metadata>

= Prior Predictive Checks with `marginaleffects` and `brms`

