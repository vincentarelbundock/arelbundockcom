#import "/.calepin/query-html.typ" as html

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Books])
#metadata((title: "Books", lang: "en", translation_key: "books")) <website-metadata>

= Books
== Model to Meaning
<model-to-meaning>
#figure(image("/files/model_to_meaning_cover.png", width: 14em, alt: "Model to Meaning cover"),
  caption: [
    Model to Meaning cover
  ]
)

#emph[How to Interpret Statistical Models in R and Python]

Arel-Bundock, Vincent. 2026. CRC Press.
#link("https://www.routledge.com/9781032908724")[Available in print from Routledge.]

#link("https://marginaleffects.com")[Free HTML version at marginaleffects.com]

Our world is complex. To make sense of it, data analysts routinely fit
sophisticated statistical or machine learning models. Interpreting the
results produced by such models can be challenging, and researchers
often struggle to communicate their findings to colleagues and
stakeholders.

This book presents a simple but powerful conceptual framework to help
analysts make sense of complex models. It offers detailed tutorials on
`marginaleffects`, a free software library for R and Python that can
compute and plot predictions, comparisons (contrasts, risk ratios,
etc.), slopes, and conduct hypothesis and equivalence tests for
#link("https://marginaleffects.com/bonus/supported_models.html")[over 100 different types of models].

- #link("https://marginaleffects.com/data/model_to_meaning_r_scripts.zip")[Full R scripts for the book]
- #link("https://marginaleffects.com/chapters/python.html")[Python code]
- #link("https://marginaleffects.com/bonus/get_started.html")[Quick Start vignette]
- #link("https://www.jstatsoft.org/article/view/v111i09")[Journal of Statistical Software article (open access)]
- #link("https://github.com/vincentarelbundock/marginaleffects-SKILL")[LLM-friendly documentation]

Author royalties are donated to the
#link("https://www.nwsm.info/")[Native Women's Shelter of Montreal] and
the
#link("https://www.againstmalaria.com/")[Against Malaria Foundation].

== Analyse Causale et Methodes Quantitatives
<analyse-causale-et-methodes-quantitatives>
#figure(image("/files/acmq_couverture.png", width: 14em, alt: "ACMQ cover"),
  caption: [
    ACMQ cover
  ]
)

#emph[Une introduction avec R, Stata et SPSS]

This French-language textbook introduces causal analysis and
quantitative methods for social science. It covers descriptive
statistics, causal inference (Neyman-Rubin framework, DAGs), common
biases, and strategies to address them, with complete code examples in
R, Stata, and SPSS.

- #link("https://www.pum.umontreal.ca/catalogue/analyse_causale_et_methodes_quantitatives")[Free electronic version]
- #link("https://www.leslibraires.ca/livres/analyse-causale-et-methodes-quantitatives-une-vincent-arel-bundock-9782760643215.html")[Paper version]
- #link("https://youtube.com/playlist?list=PLwV5Cyu4EJ1BviLt-nWJFSTjW30Tawv2R")[Video lectures on Youtube (13 hours)]
- #link("https://github.com/vincentarelbundock/ACMQ")[Slides and exercises]
