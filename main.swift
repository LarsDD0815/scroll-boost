import AppKit
import ApplicationServices

// trackpad-scroll-boost: beschleunigt kontinuierliches Scrollen (Trackpad / Magic Mouse).

let usage = """
Aufruf: trackpad-scroll-boost [--factor 2.5] [--app BUNDLE-ID]... [--all-apps]
  --factor N     Beschleunigungsfaktor (oder Umgebungsvariable SCROLL_FACTOR), Standard 2.5
  --app ID       nur in dieser App wirken (mehrfach möglich), Standard com.apple.Photos
  --all-apps     in allen Apps wirken
"""

func fail(_ message: String, code: Int32 = 1) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(code)
}

func parseFactor(_ text: String) -> Double {
    guard let value = Double(text.replacingOccurrences(of: ",", with: ".")),
          value.isFinite, value > 0, value <= 20 else {
        fail("Ungültiger Faktor „\(text)“ (erlaubt: größer 0 bis 20).", code: 64)
    }
    return value
}

var factor = 2.5
var apps: Set<String> = []
var allApps = false
var selfTest = false

if let env = ProcessInfo.processInfo.environment["SCROLL_FACTOR"] { factor = parseFactor(env) }

var args = Array(CommandLine.arguments.dropFirst())
while !args.isEmpty {
    let arg = args.removeFirst()
    switch arg {
    case "--factor":
        guard !args.isEmpty else { fail(usage, code: 64) }
        factor = parseFactor(args.removeFirst())
    case "--app":
        guard !args.isEmpty else { fail(usage, code: 64) }
        apps.insert(args.removeFirst())
    case "--all-apps": allApps = true
    case "--selftest": selfTest = true
    case "--help", "-h": print(usage); exit(0)
    default: fail("Unbekannte Option \(arg)\n\(usage)", code: 64)
    }
}
if apps.isEmpty { apps = ["com.apple.Photos"] }

// Alle Deltas zuerst lesen, dann schreiben: Das Setzen von DeltaAxis überschreibt
// intern die Pixel- und Festkommawerte, deshalb kommt es zuerst.
// Die Phasenfelder (scrollPhase / momentumPhase) bleiben unangetastet.
func scale(_ event: CGEvent, by factor: Double) {
    let axes: [(line: CGEventField, fixed: CGEventField, point: CGEventField)] = [
        (.scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventPointDeltaAxis1),
        (.scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2, .scrollWheelEventPointDeltaAxis2),
    ]
    let originals = axes.map {
        (line: event.getIntegerValueField($0.line),
         fixed: event.getDoubleValueField($0.fixed),
         point: event.getIntegerValueField($0.point))
    }
    // Von Null weg runden, damit kleine Bewegungen nicht verschwinden.
    func scaled(_ v: Int64) -> Int64 { Int64((Double(v) * factor).rounded(.awayFromZero)) }

    for (axis, o) in zip(axes, originals) {
        event.setIntegerValueField(axis.line, value: scaled(o.line))
    }
    for (axis, o) in zip(axes, originals) {
        event.setDoubleValueField(axis.fixed, value: o.fixed * factor)
        event.setIntegerValueField(axis.point, value: scaled(o.point))
    }
}

if selfTest {
    guard let e = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2, wheel1: -20, wheel2: 8, wheel3: 0)
    else { fail("Testevent konnte nicht erzeugt werden.") }
    e.setIntegerValueField(.scrollWheelEventMomentumPhase, value: 2)
    func dump(_ label: String) {
        let f: [(String, CGEventField)] = [
            ("line1", .scrollWheelEventDeltaAxis1), ("line2", .scrollWheelEventDeltaAxis2),
            ("point1", .scrollWheelEventPointDeltaAxis1), ("point2", .scrollWheelEventPointDeltaAxis2),
            ("continuous", .scrollWheelEventIsContinuous), ("momentum", .scrollWheelEventMomentumPhase)]
        print(label, f.map { "\($0.0)=\(e.getIntegerValueField($0.1))" }.joined(separator: " "),
              "fixed1=\(e.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1))",
              "fixed2=\(e.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2))")
    }
    dump("vorher: ")
    scale(e, by: factor)
    dump("nachher:")
    exit(0)
}

let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
if !AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary) {
    fail("""
    Die Bedienungshilfen-Berechtigung fehlt.
    Öffne Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen und
    aktiviere dort das Programm, das dieses Tool startet (z. B. Terminal) bzw.
    trackpad-scroll-boost selbst. Danach das Tool neu starten.
    """, code: 77)
}

var tap: CFMachPort?

let callback: CGEventTapCallBack = { _, type, event, _ in
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    if type == .scrollWheel,
       event.getIntegerValueField(.scrollWheelEventIsContinuous) == 1,
       allApps || apps.contains(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "") {
        scale(event, by: factor)
    }
    return Unmanaged.passUnretained(event)
}

tap = CGEvent.tapCreate(
    tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
    eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
    callback: callback, userInfo: nil)

guard let port = tap else {
    fail("Event-Tap konnte nicht erstellt werden. Prüfe die Bedienungshilfen-Berechtigung.", code: 77)
}
CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
CGEvent.tapEnable(tap: port, enable: true)

print("trackpad-scroll-boost läuft: Faktor \(factor), \(allApps ? "alle Apps" : apps.sorted().joined(separator: ", ")). Beenden mit Ctrl-C.")
fflush(stdout)
RunLoop.main.run()
