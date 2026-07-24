#let _calepin-document-element = document
#import "/.calepin/calepin.typ": *
#let document = _calepin-document-element

#let _calepin-expected-generation = "b89c4ad9b0bcb09a-1349cde127705c16"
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



#let _raw-chunk-langs = ("python", "r", "mermaid", "dot", "tikz", "d2")
#show raw.where(block: true, lang: "typ", theme: auto): it => _without-raw-chunk-transforms(() => _html-themed-raw-block(it))
#show raw.where(block: true, lang: "typst", theme: auto): it => _without-raw-chunk-transforms(() => _html-themed-raw-block(it))
#show raw.where(block: true, lang: "python", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("python", it) }
#show raw.where(block: true, lang: "r", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("r", it) }
#show raw.where(block: true, lang: "mermaid", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("mermaid", it) }
#show raw.where(block: true, lang: "dot", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("dot", it) }
#show raw.where(block: true, lang: "tikz", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("tikz", it) }
#show raw.where(block: true, lang: "d2", theme: auto): it => if _disable-raw-chunk-transforms.get() { _html-themed-raw-block(it) } else { chunk_from_raw_plain("d2", it) }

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

#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#set document(title: [Recherche])
#metadata((title: "Recherche", lang: "fr", translation_key: "research", slug: "recherche")) <website-metadata>

= Recherche
Les données et le code utilisés dans mes recherches sont généralement
archivés par l'#link("https://osf.io/w3kf4/")[Open Science Foundation.]

== Livres
<livres>
- Arel-Bundock, Vincent. 2026. #emph[Model to Meaning: How to Interpret
  Statistical Models with `marginaleffects` for R and Python. CRC
  Press.]
  - #link("https://marginaleffects.com")[Version en ligne gratuite]
  - #link("https://routledge.com/9781032908724")[Version papier]
    disponible chez Routledge.
  - #link("https://doi.org/10.1080/01621459.2026.2626478")[Compte rendu]
    du professeur Betancourt dans le #emph[Journal of the American
    Statistical Association.]
- Arel-Bundock. 2021.
  #link("/research/arel-bundock_2021_analyse_causale_et_methodes_quantitatives.pdf")[Analyse Causale et Méthodes Quantitatives.]
  Presses de l'Université de Montréal.

== Articles
<articles>
- Arel-Bundock, Briggs, Doucouliagos, Avina Mendoza, and Stanley. 2026
  #link("/research/arel-bundock_briggs_doucouliagos_avina_stanley_2025_quantitative_political_science_research_is_greatly_underpowered.pdf")[Quantitative political science research is greatly underpowered.]
  #emph[Journal of Politics]
- Arel-Bundock, Pelc. 2026
  #link("/research/arel-bundock_pelc_2025_buy_in_for_buyouts_attitudes_toward_compensation_for_reforms.pdf")[Buy-in for buyouts: attitudes toward compensation for reforms.]
  #emph[Journal of Politics.]
- Rohrer, Arel-Bundock. 2026.
  #link("/research/rohrer_arel-bundock_2025_models_as_prediction_machines_how_to_convert_confusing_coefficients_into_clear_quantities.pdf")[Models as prediction machines: How to convert confusing coefficients into clear quantities].
  #emph[Advances in Methods and Practices in Psychological Science.]
- Fraccaroli, Arel-Bundock, Blyth. 2026.
  #link("https://doi.org/10.1080/13563467.2025.2504392")[What do central bankers talk about when they talk about inflation? The rise and fall of inflation narratives.]
  #emph[New Political Economy.]
- Roland, Arel-Bundock, Crasnic, Romgens. 2025.
  #link("/research/roland_arel-bundock_crasnic_romgens_2025_what_do_citizens_in_tax_havens_think.pdf")[What do citizens in tax havens think? The EU blacklist and public opinion in Switzerland].
  #emph[Journal of European Integration.]
- Arel-Bundock, Greifer, Heiss. 2024.
  #link("/research/arel-bundock_greifer_heiss_2024_how_to_interpret_statistical_models_using_marginaleffects_in_r_and_python.pdf")[How to interpret statistical models using marginaleffects in R and Python.]
  #emph[Journal of Statistical Software.]
- Arel-Bundock, McCrain. 2024.
  #link("/research/arel-bundock_mccrain_2023_software_citations_in_political_science.pdf")[Software citations in political science.]
  #emph[PS: Political Science.]
- Arel-Bundock, Lechner. 2024.
  #link("/research/arel-bundock_lechner_2024_the_power_of_boilerplate_bilateralism_plurilateralism_and_the_international_tax_system.pdf")[The power of boilerplate: bilateralism, plurilateralism, and the international tax system.]
  #emph[International Interactions.]
- Avina, Arel-Bundock, Blais, De la Feria, Harell. 2023.
  #link("/research/avina_arel-bundock_blais_de_la_feria_harell_2023_outgroup_bias_and_the_unacceptability_of_tax_fraud.pdf")[Outgroup bias and the unacceptability of tax fraud.]
  #emph[Political Studies Review.]
- Arel-Bundock, Blais. 2023.
  #link("/research/arel-bundock_blais_2023_where_should_multinationals_pay_taxes.pdf")[Where Should Multinationals Pay Taxes?]
  #emph[International Studies Quarterly.]
- St-Georges, Arel-Bundock, Blais, Avina. 2023.
  #link("/research/st_georges_arel-bundock_blais_avina_2023_jobs_and_punishment_public_opinion_on_leniency_for_white_collar_crime.pdf")[Jobs and punishment: public opinion on leniency for white-collar crime.]
  #emph[Political Research Quarterly.]
- Arel-Bundock. 2022.
  #link("/research/arel-bundock_2022_the_double_bind_of_qualitative_comparative_analysis.pdf")[The double bind of qualitative comparative analysis.]
  #emph[Sociological Methods and Research.]
- Arel-Bundock. 2022.
  #link("/research/arel-bundock_2022_modelsummary_data_and_model_summaries_in_r.pdf")[modelsummary: data and model summaries in R.]
  #emph[Journal of Statistical Software.]
- Blais, Guntermann, Arel-Bundock, Dassonneville, Laslier,
  Peloquin-Skulski. 2022.
  #link("/research/blais_guntermann_arel-bundock_dassonneville_laslier_péloquin_skulski_2022_party_preference_representation.pdf")[Party preference representation.]
  #emph[Party Politics.]
- Nadeau, Daoust, Arel-Bundock. 2020.
  #link("/research/nadeau_daoust_arel-bundock_2020_the_market_the_state_and_satisfaction_with_democracy.pdf")[The market, the state, and satisfaction with democracy.]
  #emph[West European Politics.]
- Arel-Bundock, Peinhardt, Pond. 2020.
  #link("/research/arel-bundock_peinhardt_pond_2020_political_risk_insurance_a_new_firm_level_dataset.pdf")[Political risk insurance: a new firm-level dataset.]
  #emph[Journal of Conflict Resolution.]
- Sevi, Avina, Peloquin-Skulski, Heisbourg, Vegas, Coulombe,
  Arel-Bundock, Loewen, Blais. 2020.
  #link("/research/sevi_avina_peloquin-skulski_heisbourg_vegas_coulombe_arel-bundock_loewen_blais_2020_logarithmic_vs_linear_visualizations_of_covid_19_cases_do_not_affect_citizens_support_for_confinement.pdf")[Logarithmic vs.~linear visualizations of COVID-19 cases do not affect citizens' support for confinement.]
  #emph[Canadian Journal of Political Science.]
- Arel-Bundock, Pelc. 2019.
  #link("/research/arel-bundock_pelc_2018_when_can_multiple_imputation_improve_regression_estimates.pdf")[When Can Multiple Imputation Improve Regression Estimates?]
  #emph[Political Analysis.]
- Johnson, Arel-Bundock, Portniaguine. 2019.
  #link("/research/johnson_arel-bundock_portniaguine_2019_adding_rooms_onto_a_house_we_love_central_banking_after_the_global_financial_crisis.pdf")[Adding rooms onto a house we love: central banking after the global financial crisis.]
  #emph[Public Administration.]
- Nadeau, Arel-Bundock, Daoust. 2019.
  #link("/research/nadeau_arel-bundock_daoust_2019_satisfaction_with_democracy_and_the_american_dream.pdf")[Satisfaction with democracy and the American dream.]
  #emph[Journal of Politics.]
- Arel-Bundock, Blais, Dassonneville. 2019.
  #link("/research/arel-bundock_blais_dassonneville_2019_do_voters_benchmark_economic_performance.pdf")[Do voters benchmark economic performance?]
  #emph[British Journal of Political Science]
- Sevi, Arel-Bundock, Blais. 2018.
  #link("/research/sevi_arel-bundock_blais_2018_do_women_get_fewer_votes_no.pdf")[Do women get fewer votes? No.]
  #emph[Canadian Journal of Political Science.]
- Arel-Bundock, Parinandi. 2018.
  #link("/research/arel-bundock_parinandi_2018_conditional_tax_competition_in_the_american_states.pdf")[Conditional tax competition in the American States.]
  #emph[Journal of Public Policy.]
- Arel-Bundock, Enevoldsen, Yetman. 2018.
  #link("/research/arel-bundock_enevoldsen_yetman_2018_countrycode_an_r_package_to_convert_country_names_and_country_codes.pdf")[Countrycode: an R package to convert country names and country codes.]
  #emph[The Journal of Open Source Software.]
- Arel-Bundock. 2017.
  #link("/research/arel-bundock_2017_the_unintended_consequences_of_bilateralism_treaty_shopping_and_international_tax_policy.pdf")[The Unintended Consequences of Bilateralism: Treaty Shopping and International Tax Policy.]
  #emph[International Organization.]
- Arel-Bundock. 2017.
  #link("/research/arel-bundock_2017_the_political_determinants_of_foreign_direct_investment_a_firm_level_analysis.pdf")[The political determinants of foreign direct investment: a firm-level analysis.]
  #emph[International Interactions.]
- Arel-Bundock, Atkinson, Potter. 2015.
  #link("/research/arel-bundock_atkinson_potter_2015_the_limits_of_foreign_aid_diplomacy_how_bureaucratic_design_shapes_aid_distribution.pdf")[The limits of foreign aid diplomacy: how bureaucratic design shapes aid distribution.]
  #emph[International Studies Quarterly.]
- Clark, Arel-Bundock. 2013.
  #link("/research/clark_arel-bundock_2013_independent_but_not_indifferent_partisan_bias_in_monetary_policy_at_the_fed.pdf")[Independent but not indifferent: partisan bias in monetary policy at the Fed.]
  #emph[Economics & Politics.]

== Chapitres et comptes rendus
<chapitres-et-comptes-rendus>
- Heitmüller, Hearson, Arel-Bundock. 2023.
  #link("/research/heitmuller_hearson_arel-bundock_2023_tax_treaty_norms_among_lower-income_countries_and_the_role_of_the_un_model_past_present_and_potential.pdf")[Tax treaty norms among lower-income countries and the role of the UN model: past, present and potential.]
  #emph[International Center for Tax & Development.]
- Arel-Bundock, Worthington. 2020.
  #link("/research/arel-bundock_worthington_2020_merging_interests_when_domestic_firms_shapes_FDI_policy.pdf")[\(Book Review) Merging interests: When domestic firms shape FDI policy.]
  #emph[Perspectives on Politics.]
