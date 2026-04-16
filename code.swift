// Experiments in Four Dimensions
// Based on the book "Experiments in Four Dimensions"
// by David L. Heiserman
// Copyright 1983, TAB Books Inc., Blue Ridge Summit PA
//
// Refactored from Applesoft BASIC to Swift

import Foundation

// MARK: - State

var c = Array(repeating: Array(repeating: Array(repeating: 0.0, count: 5), count: 33), count: 3)
var nd = 0   // number of dimensions (1–4)
var np = 0   // number of points (1–32)
var t  = 1   // 1 = showing original, 2 = showing transformed
let separator = String(repeating: "=", count: 39)
var mess = ""

// MARK: - Helpers

func clearScreen() {
    print("\u{1B}[2J\u{1B}[H", terminator: "")
}

func strikeAnyKey() {
    print("STRIKE ANY KEY TO RETURN TO MAIN MENU")
    _ = readLine()
}

func inputDouble(_ prompt: String) -> Double? {
    print(prompt, terminator: "")
    guard let line = readLine()?.trimmingCharacters(in: .whitespaces),
          let val = Double(line) else { return nil }
    return val
}

func inputInt(_ prompt: String) -> Int? {
    guard let val = inputDouble(prompt) else { return nil }
    return Int(val)
}

func formatted(_ value: Double) -> String {
    let truncated = (value * 1000).rounded(.towardZero) / 1000.0
    return String(truncated == 0.0 ? 0.0 : truncated)
}

// MARK: - Setup

func setup() {
    clearScreen()
    print("EXPERIMENTS IN FOUR DIMENSIONS")
    print("-- SETUP ROUTINE --")
    print(separator)
    print()

    while true {
        print("HOW MANY DIMENSIONS? ", terminator: "")
        guard let line = readLine()?.trimmingCharacters(in: .whitespaces),
              let val = Int(line), val >= 1, val <= 4 else {
            print("\nENTRY ERROR.  TRY AGAIN ...\n")
            continue
        }
        nd = val
        break
    }

    let (dimWord, dimLabel): (String, String)
    switch nd {
    case 1:  (dimWord, dimLabel) = ("ONE",   " DIMENSION")
    case 2:  (dimWord, dimLabel) = ("TWO",   " DIMENSIONS")
    case 3:  (dimWord, dimLabel) = ("THREE", " DIMENSIONS")
    default: (dimWord, dimLabel) = ("FOUR",  " DIMENSIONS")
    }

    mess = "EXPERIMENTS IN \(dimWord)\(dimLabel)\n\(separator)"
}

// MARK: - Display (Pack and Print)

func packAndPrint() {
    clearScreen()
    print(mess)
    print()
    print("SUMMARY OF CURRENT POINTS:")
    print()

    if np > 0 {
        for n in 1...np {
            let coords = (1...nd).map { formatted(c[1][n][$0]) }.joined(separator: ",")
            let label  = t > 1 ? "P/\(n)" : "P\(n)"
            print("\(label)=(\(coords))")
        }
    }
    print()
}

// MARK: - New Coordinates

func newCoordinates() {
    clearScreen()
    print(mess)
    print()

    while true {
        print("HOW MANY POINTS (1-32)? ", terminator: "")
        guard let line = readLine()?.trimmingCharacters(in: .whitespaces),
              let val = Int(line), val >= 1, val <= 32 else {
            print("\nENTRY ERROR. TRY AGAIN ...\n")
            continue
        }
        np = val
        break
    }

    clearScreen()
    print(mess)
    print()
    var axisPrompt = "AS X"
    if nd > 1 { axisPrompt += ",Y" }
    if nd > 2 { axisPrompt += ",Z" }
    if nd > 3 { axisPrompt += ",W" }
    print("ENTER YOUR \(np) POINT COORDINATE\(np > 1 ? "S" : "")")
    print(axisPrompt)
    print()

    for n in 1...np {
        while true {
            print("     P\(n)=", terminator: "")
            guard let line = readLine() else { continue }
            let parts = line.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
            guard parts.count == nd else {
                print("Please enter \(nd) value(s) separated by commas.")
                continue
            }
            for x in 1...nd {
                c[1][n][x] = parts[x - 1]
                c[2][n][x] = parts[x - 1]
            }
            break
        }
    }

    packAndPrint()
    strikeAnyKey()
}

// MARK: - Edit Coordinates

func editCoordinates() {
    while true {
        packAndPrint()
        print("WHICH POINT DO YOU WANT TO EDIT?")
        print("(STRIKE 'RETURN' TO RETURN TO MAIN MENU) ", terminator: "")
        guard let input = readLine(), !input.isEmpty else { return }

        let cleaned = input.hasPrefix("P") ? String(input.dropFirst()) : input
        guard let pe = Int(cleaned.trimmingCharacters(in: .whitespaces)), pe >= 1, pe <= np else {
            print("\nENTRY ERROR. TRY AGAIN ...")
            continue
        }

        print("     P\(pe)=", terminator: "")
        guard let valLine = readLine() else { continue }
        let parts = valLine.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count == nd else {
            print("ENTRY ERROR.")
            continue
        }
        for x in 1...nd {
            c[1][pe][x] = parts[x - 1]
        }
    }
}

// MARK: - Translation

func translation() {
    t = 2
    clearScreen()
    print(mess)
    print("SPECIFY THE TRANSLATION TERM\(np > 1 ? "S" : ""):")
    print()

    var tx = Array(repeating: 0.0, count: 5)
    tx[1] = inputDouble("          TX=") ?? 0
    if nd > 1 { tx[2] = inputDouble("          TY=") ?? 0 }
    if nd > 2 { tx[3] = inputDouble("          TZ=") ?? 0 }
    if nd > 3 { tx[4] = inputDouble("          TW=") ?? 0 }

    if np > 0 {
        for n in 1...np {
            for x in 1...nd { c[1][n][x] += tx[x] }
        }
    }

    packAndPrint()
    strikeAnyKey()
}

// MARK: - Scaling

func scaling() {
    t = 2
    clearScreen()
    print(mess)
    print("SPECIFY THE SCALING FACTOR\(nd > 1 ? "S" : ""):")
    print()

    var kx = Array(repeating: 1.0, count: 5)
    kx[1] = inputDouble("          KX=") ?? 1
    if nd > 1 { kx[2] = inputDouble("          KY=") ?? 1 }
    if nd > 2 { kx[3] = inputDouble("          KZ=") ?? 1 }
    if nd > 3 { kx[4] = inputDouble("          KW=") ?? 1 }

    if np > 0 {
        for n in 1...np {
            for x in 1...nd { c[1][n][x] *= kx[x] }
        }
    }

    packAndPrint()
    strikeAnyKey()
}

// MARK: - Rotation

func rotation() {
    t = 2
    clearScreen()
    print(mess)
    print()

    guard nd > 1 else {
        print("YOU CANNOT ROTATE IN JUST ONE DIMENSION.")
        strikeAnyKey()
        return
    }

    print("SPECIFY AN ANGLE OF ROTATION")
    guard let ang = inputDouble("") else { return }
    let rad = ang * (.pi / 180.0)

    var t1 = 0, t2 = 0

    switch nd {
    case 2:
        t1 = 1; t2 = 2

    case 3:
        clearScreen()
        print(mess)
        print("\nAXES OF ROTATION:\n")
        print("     1 -- X AXIS")
        print("     2 -- Y AXIS")
        print("     3 -- Z AXIS")

        while true {
            print("SELECT ONE ... ", terminator: "")
            guard let k = readLine()?.trimmingCharacters(in: .whitespaces),
                  let v = Int(k), v >= 1, v <= 3 else {
                strikeAnyKey(); continue
            }
            switch v {
            case 1: t1 = 2; t2 = 3
            case 2: t1 = 1; t2 = 3
            default: t1 = 1; t2 = 2
            }
            break
        }

    default: // nd == 4
        clearScreen()
        print(mess)
        print("\nPLANES OF ROTATION:\n")
        print("     1 -- X-Y PLANE")
        print("     2 -- X-Z PLANE")
        print("     3 -- X-W PLANE")
        print("     4 -- Y-Z PLANE")
        print("     5 -- Y-W PLANE")
        print("     6 -- Z-W PLANE")

        while true {
            print("SELECT ONE ... ", terminator: "")
            guard let k = readLine()?.trimmingCharacters(in: .whitespaces),
                  let v = Int(k), v >= 1, v <= 6 else {
                strikeAnyKey(); continue
            }
            switch v {
            case 1: t1 = 3; t2 = 4
            case 2: t1 = 2; t2 = 4
            case 3: t1 = 2; t2 = 3
            case 4: t1 = 1; t2 = 4
            case 5: t1 = 1; t2 = 3
            default: t1 = 1; t2 = 2
            }
            break
        }
    }

    print("\nOK")
    let cosRad = cos(rad)
    let sinRad = sin(rad)
    if np > 0 {
        for n in 1...np {
            let r1 = c[1][n][t1] * cosRad - c[1][n][t2] * sinRad
            let r2 = c[1][n][t1] * sinRad + c[1][n][t2] * cosRad
            c[1][n][t1] = r1
            c[1][n][t2] = r2
        }
    }

    packAndPrint()
    strikeAnyKey()
}

// MARK: - Length Calculation

func lengthCalculation() {
    while true {
        packAndPrint()

        var e1 = 0
        while true {
            print("SPECIFY ONE OF THE ENDPOINTS: P", terminator: "")
            guard let line = readLine()?.trimmingCharacters(in: .whitespaces),
                  let val = Int(line), val >= 1, val <= np else {
                print("\nENTRY ERROR. TRY AGAIN ...")
                continue
            }
            e1 = val; break
        }

        var e2 = 0
        while true {
            print("SPECIFY THE SECOND ENDPOINT:  P", terminator: "")
            guard let line = readLine()?.trimmingCharacters(in: .whitespaces),
                  let val = Int(line), val >= 1, val <= np else {
                print("\nENTRY ERROR. TRY AGAIN ...")
                continue
            }
            e2 = val; break
        }

        clearScreen()
        print(mess)
        print()
        print("THE LENGTH OF A LINE BETWEEN POINTS")
        print("P\(e1) AND P\(e2) IS: ", terminator: "")

        var sumSq = 0.0
        for x in 1...nd {
            let diff = c[1][e2][x] - c[1][e1][x]
            sumSq += diff * diff
        }
        let length = sqrt(sumSq)
        print(formatted(length))
        print()

        let cosineLabel = nd > 1 ? "COSINES" : "COSINE"
        let areIs       = nd > 1 ? "ARE:"    : "IS:"
        print("THE DIRECTION \(cosineLabel) FOR THAT LINE \(areIs)")
        print()

        let axisLabels = ["A", "B", "C", "D"]
        let invLength  = 1.0 / length
        for x in 1...nd {
            let cosine = ((c[1][e2][x] - c[1][e1][x]) * invLength * 1000).rounded(.towardZero) / 1000.0
            print("          \(axisLabels[x - 1])=\(cosine)")
        }
        print()

        print("DO YOU WANT TO FIND ANOTHER LENGTH (Y/N)?")
        let k = readLine()?.uppercased() ?? ""
        if k == "Y" { continue }
        break
    }
}

// MARK: - Restore

func restore() {
    t = 1
    if np > 0 {
        for n in 1...np { c[1][n] = c[2][n] }
    }
    packAndPrint()
    strikeAnyKey()
}

// MARK: - Main Menu

func mainMenu() {
    while true {
        clearScreen()
        print(mess)
        print()
        print("MAIN MENU")
        print()
        print("     1 -- SPECIFY ALL NEW COORDINATES")
        print("     2 -- DISPLAY CURRENT COORDINATES")
        print("     3 -- EDIT CURRENT COORDINATES")
        print("     4 -- TRANSLATE THE COORDINATES")
        print("     5 -- SCALE THE COORDINATES")
        print("     6 -- ROTATE THE COORDINATES")
        print("     7 -- CALCULATE LENGTHS OF LINES")
        print("     8 -- RESTORE ORIGINAL COORDINATES")
        print("     9 -- QUIT THE PROGRAM")
        print()
        print("SELECT ONE ... ", terminator: "")

        guard let line = readLine()?.trimmingCharacters(in: .whitespaces),
              let choice = Int(line), choice >= 1, choice <= 9 else {
            print("\nENTRY ERROR. TRY AGAIN ...")
            continue
        }

        switch choice {
        case 1: t = 1; newCoordinates()
        case 2: packAndPrint(); strikeAnyKey()
        case 3: editCoordinates()
        case 4: translation()
        case 5: scaling()
        case 6: rotation()
        case 7: lengthCalculation()
        case 8: restore()
        case 9: clearScreen(); return
        default: break
        }
    }
}

// MARK: - Entry Point

setup()
mainMenu()
