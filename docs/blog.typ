#import "@preview/calepin:0.0.1" as calepin
#import "/assets/academic.typ" as site

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Blog])
#metadata((title: "Blog", lang: "en", translation_key: "blog")) <website-metadata>

= Blog

All posts, sorted from newest to oldest.

#site.listing("Posts", kind: "post")
