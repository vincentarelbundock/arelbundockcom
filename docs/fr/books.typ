#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Livres])
#metadata((title: "Livres", lang: "fr", translation_key: "books", slug: "livres")) <website-metadata>

= Livres
== Model to Meaning
<model-to-meaning>
#figure(image("/files/model_to_meaning_cover.png", width: 14em, alt: "Model to Meaning cover"),
  caption: [
    Model to Meaning cover
  ]
)

#emph[How to Interpret Statistical Models in R and Python]

Arel-Bundock, Vincent. 2026. CRC Press.
#link("https://www.routledge.com/9781032908724")[Version papier chez Routledge.]

#link("https://marginaleffects.com")[Version HTML gratuite sur marginaleffects.com]

Ce livre propose un cadre conceptuel simple mais puissant pour donner un
sens aux modèles complexes. Il offre des tutoriels détaillés sur
`marginaleffects`, un progiciel libre pour R et Python qui permet de
calculer et de visualiser des prédictions, des comparaisons (contrastes,
rapports de risque, etc.), des pentes, et de réaliser des tests
d'hypothèses et d'équivalence pour
#link("https://marginaleffects.com/bonus/supported_models.html")[plus de 100 types de modèles].

- #link("https://marginaleffects.com/data/model_to_meaning_r_scripts.zip")[Scripts R complets]
- #link("https://marginaleffects.com/chapters/python.html")[Code Python]
- #link("https://marginaleffects.com/bonus/get_started.html")[Démarrage rapide]
- #link("https://www.jstatsoft.org/article/view/v111i09")[Article dans le Journal of Statistical Software (libre accès)]

Les redevances sont versées au
#link("https://www.nwsm.info/")[Foyer pour femmes autochtones de Montréal]
et à
#link("https://www.againstmalaria.com/")[Against Malaria Foundation].

== Analyse Causale et Méthodes Quantitatives
<analyse-causale-et-méthodes-quantitatives>
#figure(image("/files/acmq_couverture.png", width: 14em, alt: "ACMQ cover"),
  caption: [
    ACMQ cover
  ]
)

#emph[Une introduction avec R, Stata et SPSS]

- #link("https://www.pum.umontreal.ca/catalogue/analyse_causale_et_methodes_quantitatives")[Version électronique #emph[gratuite] en libre accès]
- #link("https://www.leslibraires.ca/livres/analyse-causale-et-methodes-quantitatives-une-vincent-arel-bundock-9782760643215.html")[Version papier à prix raisonnable]
  (redevances versées à une #link("http://www.nwsm.info/")[OSBL])
- #link("/files/acmq_ch1.pdf")[Chapitre 1 en format PDF]
- #link("https://youtube.com/playlist?list=PLwV5Cyu4EJ1BviLt-nWJFSTjW30Tawv2R")[Capsules vidéo sur Youtube (13 heures)]
- #link("https://github.com/vincentarelbundock/ACMQ")[Diapositives sous licence "Creative Commons"]
- #link("https://github.com/vincentarelbundock/ACMQ")[Exercices]
- #link("https://github.com/vincentarelbundock/ACMQ")[Tutoriel R interactif]

=== Les Presses de l'Université de Montréal écrivent:
<les-presses-de-luniversité-de-montréal-écrivent>
#quote(block: true)[
Ce livre offre une introduction intégrée à la théorie de l'analyse
causale et aux méthodes quantitatives qui permettent d'évaluer les
relations de cause à effet en sciences sociales. Il présente les outils
classiques de l'analyse descriptive (visualisation, probabilités,
statistiques descriptives, inférence statistique et régression
linéaire), les cadres théoriques qui facilitent le saut entre
description et causalité (modèle Neyman-Rubin et graphes orientés
acycliques), les défis de l'inférence causale (biais par variable omise,
de sélection, de mesure et de simultanéité) ainsi que les stratégies
pour les déjouer. Les exemples tirés de plusieurs disciplines en
sciences sociales sont accompagnés de syntaxes informatiques complètes
pour R, Stata et SPSS, et des annexes de mathématiques et de
statistiques viennent ici soutenir les explications données.
]

=== Table des matières
<table-des-matières>
==== Partie I: Analyse descriptive
<partie-i-analyse-descriptive>
+ Visualisation
+ Probabilités
+ Statistiques descriptives
+ Inférence statistique
+ Régression linéaire

==== Partie II: Analyse causale
<partie-ii-analyse-causale>
#block[
#set enum(numbering: "1.", start: 6)
+ Graphes orientés acycliques
+ Problème fondamental de l'inférence causale (modèle Neyman-Rubin)
]

==== Partie III: Problèmes
<partie-iii-problèmes>
#block[
#set enum(numbering: "1.", start: 8)
+ Biais par variable omise
+ Biais de sélection
+ Biais de mesure
+ Biais de simultanéité
]

==== Partie IV: Solutions
<partie-iv-solutions>
#block[
#set enum(numbering: "1.", start: 12)
+ Expériences
+ Expériences naturelles
+ Variables instrumentales
+ Observations répétées ou hiérarchiques
+ Modèle linéaire généralisé
+ Modération: effets hétérogènes
+ Médiation: mécanisme causal
]

==== Partie V: Annexes
<partie-v-annexes>
#block[
#set enum(numbering: "1.", start: 19)
+ Mathématiques
+ Statistiques
+ R
+ Stata
+ SPSS
]

=== Errata
<errata>
- p.65 Tableau 4.1: La variance entre échantillon devrait être égale à
  6.68. Dans `R` nous avons: `var(c(96.6, 98.4, 102.6, 98))` Par défaut,
  `R` applique
  #link("https://en.wikipedia.org/wiki/Bessel%27s_correction")[la correction de Bessel]
  au calcul de la variance. Sans cette correction, l'estimé de la
  variance échantillonale serait 5.
- p.192 Chapitre 12, section « Biais de simultanéité »: il faudrait lire
  « le coefficient $alpha_1$ est égal à zéro » plutôt que $alpha_0$. Dans
  une expérience aléatoire, $Y$ n'influence plus $X$. Merci à O. A.
- Dans la version papier je recommande un livre de Monogan. L'auteur a
  depuis plaidé coupable d'un crime grave. Je ne recommande #emph[pas]
  d'acheter ou de consulter son livre.
