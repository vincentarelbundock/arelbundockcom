#import "@preview/calepin:0.0.1" as calepin
#import "/assets/academic.typ" as site

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Blogue])
#metadata((title: "Blogue", lang: "fr", translation_key: "blog", slug: "blogue")) <website-metadata>

= Blogue

Tous les billets, du plus recent au plus ancien.

#site.listing("Billets", kind: "post")
