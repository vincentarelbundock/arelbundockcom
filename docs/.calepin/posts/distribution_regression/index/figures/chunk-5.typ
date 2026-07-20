#show figure: set block(breakable: false)
#figure( // start preamble figure
  
  kind: "tinytable",
  supplement: "Table", // end preamble figure

block[ // start block

  #let style-dict = (
    // tinytable style-dict after
    "0_1": 0, "1_1": 0, "2_1": 0, "3_1": 0, "4_1": 0, "5_1": 0, "6_1": 0, "7_1": 0, "8_1": 0, "9_1": 0, "10_1": 0, "11_1": 0, "12_1": 0, "13_1": 0, "14_1": 0, "15_1": 0, "16_1": 0, "17_1": 0, "18_1": 0, "19_1": 0, "20_1": 0, "0_0": 1, "1_0": 1, "2_0": 1, "3_0": 1, "4_0": 1, "5_0": 1, "6_0": 1, "7_0": 1, "8_0": 1, "9_0": 1, "10_0": 1, "11_0": 1, "12_0": 1, "13_0": 1, "14_0": 1, "15_0": 1, "16_0": 1, "17_0": 1, "18_0": 1, "19_0": 1, "20_0": 1
  )

  #let style-array = ( 
    // tinytable cell style after
    (align: center,),
    (align: left,),
  )

  // Helper function to get cell style
  #let get-style(x, y) = {
    let key = str(y) + "_" + str(x)
    if key in style-dict { style-array.at(style-dict.at(key)) } else { none }
  }

  // tinytable align-default-array before
  #let align-default-array = ( left, left, ) // tinytable align-default-array here
  #show table.cell: it => {
    if style-array.len() == 0 { return it }
    
    let style = get-style(it.x, it.y)
    if style == none { return it }
    
    let tmp = it
    if ("fontsize" in style) { tmp = text(size: style.fontsize, tmp) }
    if ("color" in style) { tmp = text(fill: style.color, tmp) }
    if ("indent" in style) { tmp = pad(left: style.indent, tmp) }
    if ("underline" in style) { tmp = underline(tmp) }
    if ("italic" in style) { tmp = emph(tmp) }
    if ("bold" in style) { tmp = strong(tmp) }
    if ("mono" in style) { tmp = math.mono(tmp) }
    if ("strikeout" in style) { tmp = strike(tmp) }
    if ("smallcaps" in style) { tmp = smallcaps(tmp) }
    tmp
  }

  // tinytable align-figure before

  #table( // tinytable table start
    columns: (auto, auto),
    stroke: none,
    rows: auto,
    align: (x, y) => {
      let style = get-style(x, y)
      if style != none and "align" in style { style.align } else { left }
    },
    fill: (x, y) => {
      let style = get-style(x, y)
      if style != none and "background" in style { style.background }
    },
 table.hline(y: 1, start: 0, end: 2, stroke: 0.05em + black),
 table.hline(y: 13, start: 0, end: 2, stroke: 0.05em + black),
 table.hline(y: 21, start: 0, end: 2, stroke: 0.08em + black),
 table.hline(y: 0, start: 0, end: 2, stroke: 0.08em + black),
    // tinytable lines before

    // tinytable header start
    table.header(
      repeat: true,
[ ], [(1)],
    ),
    // tinytable header end

    // tinytable cell content after
[(Intercept)], [225.651],
[], [(12.472)],
[WeekendTRUE], [-55.462],
[], [(130.256)],
[Year], [-0.065],
[], [(0.006)],
[NumberofLocations], [-0.019],
[], [(0.000)],
[WeekendTRUE × Year], [0.028],
[], [(0.065)],
[WeekendTRUE × NumberofLocations], [-0.009],
[], [(0.008)],
[Num.Obs.], [27178],
[R2], [0.069],
[R2 Adj.], [0.069],
[AIC], [174873.7],
[BIC], [174931.2],
[Log.Lik.], [-87429.866],
[F], [401.830],
[RMSE], [6.04],

    // tinytable footer after

  ) // end table

  // tinytable align-figure after

] // end block
) // end figure