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

        //content((x,-2), [#(x * length)])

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

          if measure >= signature.at(0) {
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

#let drawtab-raw(length:1cm, ..args) = {
  args = args.pos()

  canvas(length:length, {
    import draw: *

    let space = 1
    let vspace = 0.25
    let thick = 0.5pt
    stroke(thick)

    let (x,y) = (0,0)
    let subgroup = 0
    let subgroup-array = ()
    let signature = none

    line((0,y), (rel:(0,4 * vspace)), stroke:thick*2)
    group({
      translate((space * 0.45,y + vspace * 2))
      rect((-0.15,-vspace), (rel:(0.1,vspace * 2)), fill:black)
      rect((0.15,-vspace), (rel:(-0.1,vspace * 2)), fill:black)
    })
    x += space

    for c in args {
      for (k,arg) in c {
        if "signature" == k {
          let (a,b,_) = arg
          content((x,y + vspace * 2), text(length * 0.8, weight:"bold")[#a], anchor:"south")
          content((x,y), text(length * 0.8, weight:"bold")[#b], anchor:"south")
          signature = arg

        } else if "bpm" == k {
          content((x,vspace * 6), [$note.quarter.alt$=#arg], anchor:"west")

        } else if "notearray" == k {
          let len = arg.at("len")
          let notes = arg.at("notes")
          if type(notes) == int { notes = (notes,) }

          subgroup += len
          subgroup-array.push(int(calc.log(1/len, base:2) - 2))

          let max-dy = 0
          for note in notes {
            let (kind, n) = if type(note) == int { ("normal", note) } else { note }
            let dy = y + (n - 1) * vspace

            if kind == "normal" {
              group({
                rotate(z:20deg, origin:(x - 0.02,y + dy))
                circle((x - 0.02, y + dy), radius:(0.17, 0.1), stroke:1pt, fill:(if len <= 1/4 { black } else { none }))
              })
              max-dy = calc.max(max-dy, dy)
            } else if kind == "openhat" {
              group({
                translate((x - 0.1, y + dy))
                line((-0.1, -0.1), (0.1,0.1), stroke:1pt)
                line((-0.1, 0.1), (0.1,-0.1), stroke:1pt)
              })
              circle((x - 0.2,y - vspace*4), radius:0.05, stroke:1pt)
              max-dy = calc.max(max-dy, dy - 0.1)
            }
          }

          line((x - 0.2, y + max-dy), (x - 0.2, y - 3*vspace))

        } else {
          panic("TODO:", k)
        }
      }

      content((x, -2), [#subgroup])
      if subgroup > signature.at(2)/signature.at(1) {
        panic("TODO")
      }
      if subgroup == signature.at(2)/signature.at(1) {
        content((x,-3), [#subgroup-array], anchor:"west")

        let n = subgroup-array.len()
        for (j, l) in subgroup-array.enumerate() {
          for i in range(l) {
            if j < n - 1 and subgroup-array.at(j+1) - 1 >= i {
              rect((x - 0.2 - (n - j - 1) * space, y - 3*vspace + 0.1 * i), (rel:(space, 0.03)), fill:black)
            } else {
              if j == 0 {
                rect((x - 0.2 - (n - j - 1) * space, y - 3*vspace + 0.1 * i), (rel:(space/2, 0.03)), fill:black)
              } else {
                rect((x - 0.2 - (n - j - 1) * space, y - 3*vspace + 0.1 * i), (rel:(-space/2, 0.03)), fill:black)
              }
            }
          }
        }
      }

      x += space
    }

    for i in range(5) {
      line((0, y + vspace * i), (x, y + vspace * i))
    }
  })
}

// #drawtab-raw((signature:(4,4,1), bpm:120), (notearray: (len:1/8, notes:(1, ("openhat", 5)))), (notearray:(len:1/16, notes:(4))), (notearray:(len:1/16, notes:(3))))



/*
#drumtab((4,4,1), "k k k k k k k k k k k k k k k k k k k k")

// TODO: #drumtab((4,4,1), "l8 k k k l16 k l8 k k k k k k k k k k k k k k k k")

#line(length:100%)
#drumtab((4,4,1), bpm:120, "l8 k s h o c p r b")
#drumtab((6,8,2), "l8 k l16 k k l8 k k k k k k k k k k")
#drumtab((4,4,1), "l1 k k k k")
#drumtab((2,2,2), "l8 sR> sL sR sR sL> sR sL sL")
#drumtab((4,4,1), "")
#drumtab((6,8,3), "l4 k l8 k    k     ")
*/


#let rendernotes(length:1cm, space:1, vspace:0.25, width:16cm, ..tab) = {
  tab = tab.pos()
  width = width/length

  let (x,y) = (space/2,0)
  let start = (0,0)

  canvas(length:length, {
    import draw: *
    stroke(.5pt)

    for command in tab {
      for (k,v) in command {
        if k == "init" {
          line(start, (rel:(0, 4*vspace)), stroke:1pt)
          if v == "drum" {
            rect((x - 0.2*space,vspace), (rel:(0.1,vspace*2)), fill:black)
            rect((x + 0.1*space,vspace), (rel:(0.1,vspace*2)), fill:black)
          }
          x += space * 0.75
        }
        if k == "signature" {
          let (a,b,_) = v
          content((x,y + vspace * 2), text(length * 0.8, weight:"bold")[#a], anchor:"south")
          content((x,y), text(length * 0.8, weight:"bold")[#b], anchor:"south")
          x += space * 0.75
        }
        if k == "bpm" {
          content((x - space*0.2,vspace * 6), [$note.quarter.alt$=#v], anchor:"west")
        }
        if k == "measure" {
          line((x - space/2,y), (rel:(0,4*vspace)))
        }
        if k == "subgroup" {
          if x + (v.len() - 1) * space > width {
            for i in range(5) {
              line((start.at(0),start.at(1) + vspace*i), (x,y + vspace*i))
            }
            y -= 10*vspace
            // line((0,y), (rel:(0,4*vspace)), stroke:1pt)
            x = 2*space
            start = (0,y)
          }

          for (j,n) in v.enumerate() {
            let len = n.at("len")
            let dy-max = none
            for note in n.at("notes") {
              let (note,kind) = if type(note) == array { note } else { (note, "") }
              let dy = note * vspace
              dy-max = if dy-max != none { calc.max(dy-max, dy) } else  { dy }

              if kind == "x" {
                line((x - 0.12,y + dy), (rel:(0.15,0.10)))
                line((x - 0.12,y + dy + 0.10), (rel:(0.15,-0.10)))
              } else if kind == "xo" {
                line((x - 0.12,y + dy), (rel:(0.15,0.10)))
                line((x - 0.12,y + dy + 0.10), (rel:(0.15,-0.10)))
                circle((x - 0.12,y - 0.7), radius:0.08)
              } else {
                group({
                  let center = (x,y + dy)
                  rotate(30deg, origin:center)
                  circle(center, radius:(vspace/2,vspace * 0.3), fill:if len < 1/2 { black } else { none })
                })
              }
            }
            if len < 1 { line((x - 0.11, y + dy-max), (x - 0.11, y - 0.5)) }

            if len < 1/4 {
              for i in range(int(calc.log(1/len, base:2)) - 2) {
                let N = v.len() - 1
                let w = space/2
                let dx = 0
                if j == N {
                  dx = -w
                }
                if j < N and v.at(j+1).at("len") <= len {
                  w *= 2
                }

                rect((x - 0.12 + dx, y - 0.5 + 0.1 * i), (rel:(w, 0.05)), fill:black)
              }
            }
            x += space
          }
        }
      }
    }

    for i in range(5) {
      line((start.at(0),start.at(1) + vspace*i), (x,y + vspace*i))
    }
  })
}

#let parsedrumtab(tab) = {
  tab = tab.trim()

  let res = ((init:"drum"),)

  let signature = none
  let len = 0
  let subgroup = ()
  let sub-len = 0
  let measure = 0

  if tab.len() == 0 { return res }
  for (i, c) in tab.split(regex("\s+")).enumerate() {
    if c.starts-with("sig") {
      signature = c.slice(3).split("/").map(x => int(x))
      res.push((signature: signature))
    } else if c.starts-with("l") {
      len = 1/int(c.slice(1))
    } else {
      if "kshro".split("").slice(1,-1).map(x => x in c).filter(x => x).len() == 0 {
        panic("unvalid note", c)
      }

      subgroup.push((len:len, a:subgroup.len(), notes:c.split("").slice(1,-1).map(x => 
        (k:0.5, s:2.5, h:(4.5, "x"), r:(4, "x"), o:(4.5, "xo")).at(x, default:-1))
      ))
      sub-len += len
      measure += len

      if sub-len >= signature.at(2)/signature.at(1) {
        res.push((subgroup:subgroup))
        subgroup = ()
        sub-len = 0

        let target = signature.at(0)/signature.at(1)
        if measure > target {
          panic("error")
          // let subgroup = res.pop().at("subgroup")
          // let last = subgroup.pop()
          // sub-len = measure - target
          // subgroup.push((len:last.at("len") - sub-len, notes:last.at("notes")))
          // res.push((subgroup:subgroup))
          // subgroup = ()
          // subgroup.push((len:sub-len, notes:last.at("notes")))
          // measure = target
        }
        if measure == target {
          res.push(("measure":none))
          measure = 0
        }
      }
    }
  }

  if subgroup.len() > 0 {
    res.push((subgroup:subgroup))
  }

  return res
}

// #rendernotes((init: "drum"), (signature:(4,4,1), bpm:120), (subgroup:((len:1/8, notes:(1,2)), (len:1/16, notes:(2,)), (len:1/8, notes:(3,)))))

#let tab = "sig4/4/1 l8 k k k k k k k k k k k k k k k k k k"
//#parsedrumtab(tab)
#rendernotes(..parsedrumtab(tab))

#drumtab((4,4,1), "l8 kh h sh kh")
