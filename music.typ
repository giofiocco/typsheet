#import "@preview/cetz:0.3.4": canvas, draw

// https://www.onlinedrummer.com/pages/drum-key
#let drumtab(signature, bpm:none, space:1, length:1cm, tab) = {
  canvas(length:length, {
    import draw: *
    stroke(.5pt)
    line((0,0), (0,1), stroke:1pt)
    rect((0.3,0.25), (rel:(0.1,0.5)), fill:black)
    rect((0.5,0.25), (rel:(0.1,0.5)), fill:black)
    content((1,0.75), text(length * 0.8, weight:"bold")[#signature.at(0)], anchor:"center")
    content((1,0.25), text(length * 0.8, weight:"bold")[#signature.at(1)], anchor:"center")
    if bpm != none {
      content((0.7,1.5), [$note.quarter.alt$=#bpm], anchor:"west")
    }

    let x = 2
    let note-len = signature.at(1)
    let subgroup = 0
    let measure = 0
    let note-len-array = ()

    tab = tab.trim(regex("\s"))

    if tab.trim(regex("\s")).len() > 0 {
    for (note-index, c) in tab.split(regex("\s+")).enumerate() {
      if (c.starts-with("l")) {
        note-len = int(c.slice(1))
      } else {
        let drawnote(y, kind) = {
          let dy = 0
          if kind == "x" {
            line((x - 0.2,y + 0.1), (x + 0.17,y - 0.1), stroke:1pt)
            line((x - 0.2,y - 0.1), (x + 0.17,y + 0.1), stroke:1pt)
            dy = -0.09
          } else if kind == "c" {
            line((x - 0.2,y + 0.1), (x + 0.17,y - 0.1), stroke:1pt)
            line((x - 0.2,y - 0.1), (x + 0.17,y + 0.1), stroke:1pt)
            line((x - 0.2,y), (x + 0.17,y), stroke:1pt)
            dy = -0.09
          } else if kind == "b" {
            line((x - 0.2,y), (x - 0.05, y - 0.1), (x+0.1,y), (x - 0.05, y + 0.1), close:true, fill:black)
          } else {
            group({
              stroke(1pt)
              if not (1,2).contains(note-len) {
                fill(black)
              }
              rotate(z:20deg, origin:(x - 0.02,y))
              circle((x - 0.02, y), radius:(0.17, 0.1))
            })
            dy = -0.04
          }

          if note-len > 1 {
            line((x - 0.2,y + dy), (x - 0.2,-0.5))
          }
        }

        if "kshocprb".split("").filter(x => x.len() > 0).map(x => x in c).filter(x => x).len() == 0 {
          panic("note has no base: ", note-index)
        }

        for note in c {
          if note == "k" {
            drawnote(0.125, "")
          } else if note == "h" {
            drawnote(1.125, "x")
          } else if note == "s" {
            drawnote(0.625, "")
          } else if note == "o" {
            drawnote(1.125, "x")
            circle((x - 0.2,-0.75), radius:0.1)
          } else if note == "c" {
            drawnote(1.375, "c")
          } else if note == "p" {
            drawnote(-0.125, "x")
          } else if note == "r" {
            drawnote(1, "x")
          } else if note == "b" {
            drawnote(1, "b")
          } else if note in (">","<") {
            content((x - 0.2,-0.75), "<")
          } else if note in ("R", "L") {
            content((x - 0.2,-1.25), note)
          } else {
            panic("unknown note base or modifier: ", note)
          }
        }

        note-len-array.push(calc.max(0, int(calc.log(note-len, base:2) - 2)))
        x += space
        subgroup += signature.at(1) / note-len;
        if subgroup >= signature.at(2) {
          measure += subgroup
          subgroup = 0

          for (j, l) in note-len-array.enumerate() {
            for i in range(l) {
              if j < note-len-array.len() - 1 and note-len-array.at(j+1) - 1 >= i {
                rect((x - 0.2 - (note-len-array.len() - j) * space,0.1 * (i - 5)), (rel:(space,0.03)), fill:black)
              } else {
                rect((x - 0.2 - (note-len-array.len() - j) * space,0.1 * (i - 5)), (rel:(-space/2,0.03)), fill:black)
              }
            }
          }
          note-len-array = ()

          if measure == signature.at(0) {
            line((x,0), (rel:(0,1)), stroke:1pt)
            x += space
            measure = 0
          }
        }
      }
    }
    }

    if note-len-array.len() > 0 {
      for (j, l) in note-len-array.enumerate() {
        for i in range(l) {
          if j < note-len-array.len() - 1 and note-len-array.at(j+1) - 1 >= i {
            rect((x - 0.2 - (note-len-array.len() - j) * space,0.1 * (i - 5)), (rel:(space,0.03)), fill:black)
          } else {
            if j == 0 {
              rect((x - 0.2 - (note-len-array.len() - j) * space,0.1 * (i - 5)), (rel:(space/2,0.03)), fill:black)
            } else {
              rect((x - 0.2 - (note-len-array.len() - j) * space,0.1 * (i - 5)), (rel:(-space/2,0.03)), fill:black)
            }
          }
        }
      }
    }

    for i in range(5) {
      line((0,0.25 * i), (rel:(x,0)))
    }
  })
}

// TODO: fix
#drumtab((4,4,1), "l8 k k k l16 k l8 k k k k k k k k k")

#line(length:100%)
#drumtab((4,4,1), bpm:120, "l8 k s h o c p r b")
#drumtab((6,8,2), "l8 k l16 k k l8 k k k k k k k k k k")
#drumtab((4,4,1), "l1 k k k k")
#drumtab((2,2,2), "l8 sR> sL sR sR sL> sR sL sL")
#drumtab((4,4,1), "")
#drumtab((6,8,3), "l4 k l8 k    k     ")
