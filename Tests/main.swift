import Foundation

// Minimal harness: no XCTest, because Command Line Tools ships no test runner.
var failures = 0
var checks = 0

func check(_ condition: Bool, _ what: String, _ detail: @autoclosure () -> String = "") {
    checks += 1
    if !condition {
        failures += 1
        let extra = detail()
        print("  FAIL  \(what)" + (extra.isEmpty ? "" : " — \(extra)"))
    }
}

func equal<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    check(actual == expected, what, "got \(actual), expected \(expected)")
}

func section(_ name: String) { print("\n\(name)") }

let now = Date(timeIntervalSince1970: 1_794_000_000)  // fixed clock

// Most expectations below are written against the Korean interface. Pin it so
// the result does not depend on the language of the machine running the tests.
AppLanguage.override = .korean

// Fixtures are verbatim captures from this machine, trimmed of irrelevant keys.

section("Claude — api.anthropic.com/api/oauth/usage")
do {
    let json = """
    {"five_hour":{"utilization":6.0,"resets_at":"2026-11-07T13:40:00.981920+00:00",
     "limit_dollars":null,"locked_reason":null},
     "seven_day":{"utilization":73.0,"resets_at":"2026-11-10T00:00:00.981939+00:00"},
     "seven_day_opus":null,"pace":null,"indicator":null}
    """.data(using: .utf8)!

    let reading = try parseClaudeUsage(json, planLabel: "Pro", now: now)
    equal(reading.windows.count, 2, "both windows parsed")
    equal(reading.windows[0].label, "5시간", "first window label")
    equal(reading.windows[0].usedPercent, 6.0, "five-hour utilization")
    equal(reading.windows[1].usedPercent, 73.0, "seven-day utilization")
    equal(reading.lowestRemainingPercent, 27.0, "binding window is the one with least left")
    check(reading.windows[0].resetsAt != nil, "fractional-second reset time parsed")
    equal(reading.planLabel, "Pro", "plan label carried through")
}

do {
    // Consumer accounts return null for most sibling windows; that must not throw.
    let sparse = #"{"five_hour":{"utilization":12.0},"seven_day":null}"#.data(using: .utf8)!
    let reading = try parseClaudeUsage(sparse, planLabel: nil, now: now)
    equal(reading.windows.count, 1, "null windows skipped, not fatal")
}

do {
    let profile = #"{"account":{"has_claude_max":false,"has_claude_pro":true}}"#.data(using: .utf8)!
    equal(parseClaudePlanLabel(profile), "Pro", "plan label from profile")
    let max = #"{"account":{"has_claude_max":true,"has_claude_pro":true}}"#.data(using: .utf8)!
    equal(parseClaudePlanLabel(max), "Max", "Max wins over Pro")
}

section("Claude — keychain item as `security find-generic-password -w` prints it")
do {
    // The tool prints the JSON Claude Code stored, followed by a newline.
    let printed = Data(#"{"claudeAiOauth":{"accessToken":"tok-123","subscriptionType":"max"},"mcpOAuth":{}}"#.utf8)
        + Data("\n".utf8)
    let credentials = parseClaudeCredentials(printed)
    equal(credentials?.token, "tok-123", "access token read from the tool output")
    equal(credentials?.plan, "Max", "subscription type becomes the plan label")

    // Bytes it will not print as text, such as a Korean name anywhere in the
    // blob, come out hex-encoded instead.
    let unicode = Data(#"{"claudeAiOauth":{"accessToken":"tok-456"},"mcpOAuth":{"서버":{}}}"#.utf8)
    let hex = unicode.map { String(format: "%02x", $0) }.joined() + "\n"
    equal(parseClaudeCredentials(Data(hex.utf8))?.token, "tok-456", "hex-encoded output decoded")
    equal(parseClaudeCredentials(Data(hex.utf8))?.plan, nil, "missing subscription type leaves no plan")

    check(parseClaudeCredentials(Data()) == nil, "empty output means not signed in")
    check(parseClaudeCredentials(Data(#"{"claudeAiOauth":{"accessToken":""}}"#.utf8)) == nil, "empty token rejected")
    check(parseClaudeCredentials(Data(#"{"mcpOAuth":{}}"#.utf8)) == nil, "no Claude login in the item")
    check(parseClaudeCredentials(Data("abc\n".utf8)) == nil, "odd-length garbage rejected")
    check(parseClaudeCredentials(Data("zz\n".utf8)) == nil, "non-hex garbage rejected")
}

section("ChatGPT — chatgpt.com/backend-api/codex/usage")
do {
    let json = """
    {"plan_type":"pro",
     "rate_limit":{"allowed":true,"limit_reached":false,
       "primary_window":{"used_percent":72,"limit_window_seconds":604800,
                         "reset_after_seconds":365784,"reset_at":1794408877},
       "secondary_window":null},
     "credits":{"has_credits":false,"balance":"0"}}
    """.data(using: .utf8)!

    let reading = try parseChatGPTUsage(json, now: now)
    equal(reading.windows.count, 1, "primary window only")
    equal(reading.windows[0].usedPercent, 72.0, "used_percent")
    equal(reading.windows[0].label, "7일", "604800s renders as 7일")
    equal(reading.planLabel, "Pro", "plan_type capitalised")
    equal(reading.windows[0].resetsAt, Date(timeIntervalSince1970: 1_794_408_877), "unix reset time")
}

do {
    // Plans with both a short and a long window must surface both.
    let two = """
    {"plan_type":"plus","rate_limit":{
       "primary_window":{"used_percent":40,"limit_window_seconds":18000,"reset_at":1794000900},
       "secondary_window":{"used_percent":91,"limit_window_seconds":604800,"reset_at":1794400000}}}
    """.data(using: .utf8)!
    let reading = try parseChatGPTUsage(two, now: now)
    equal(reading.windows.count, 2, "both windows parsed")
    equal(reading.windows[0].label, "5시간", "18000s renders as 5시간")
    equal(reading.lowestRemainingPercent, 9.0, "picks the window with least left")
}

section("ChatGPT fallback — ~/.codex/sessions/**/*.jsonl")
do {
    // Same shape, different key names (`primary`, `window_minutes`).
    let line = """
    {"timestamp":"2026-11-04T16:48:23.205Z","type":"event_msg","payload":{"type":"token_count",
      "info":{"total_token_usage":{"total_tokens":14123481}},
      "rate_limits":{"limit_id":"codex","plan_type":"pro",
        "primary":{"used_percent":2.0,"window_minutes":10080,"resets_at":1794408878},
        "secondary":null}}}
    """
    let reading = try parseCodexSessionRateLimits(line: line, now: now)
    equal(reading.windows[0].usedPercent, 2.0, "used_percent from session file")
    equal(reading.windows[0].label, "7일", "window_minutes converted to seconds")
    equal(reading.planLabel, "Pro", "plan from session file")
    check(reading.fetchedAt < now, "fetchedAt comes from the record, not the clock")
}

section("Antigravity — agy -p \"/quota\" (all groups → one provider)")
do {
    let json = """
    {"conversation_id":"","status":"SUCCESS","num_turns":0,
     "usage":{"input_tokens":0,"output_tokens":0,"total_tokens":0},
     "command":{"name":"usage","data":{"description":"Within each group...",
       "groups":[
         {"name":"Gemini Models","description":"Gemini Flash, Gemini Pro",
          "buckets":[{"id":"gemini-weekly","name":"Weekly Limit Remaining",
                      "window":"weekly","remaining_fraction":1,
                      "reset_time":"2026-11-14T11:50:32Z"}]},
         {"name":"Claude and GPT models","description":"Claude Opus, Claude Sonnet, GPT-OSS",
          "buckets":[{"id":"3p-weekly","name":"Weekly Limit Remaining",
                      "window":"weekly","remaining_fraction":0.25,
                      "reset_time":"2026-11-14T11:50:32Z"}]}]}}}
    """.data(using: .utf8)!

    let reading = try parseAgyQuota(json, now: now)
    equal(reading.id, .antigravity, "all agy groups collapse into Antigravity")
    equal(reading.windows.count, 2, "one window per group")
    equal(reading.windows[0].label, "Gemini", "first group label shortened")
    equal(reading.windows[0].usedPercent, 0.0, "remaining 1.0 means 0% used")
    equal(reading.windows[1].label, "Claude/GPT", "second group label shortened")
    equal(reading.windows[1].usedPercent, 75.0, "remaining 0.25 means 75% used")
    check(reading.windows[0].resetsAt != nil, "Z-suffixed reset time parsed")
}

do {
    equal(agyGroupLabel("Gemini Models"), "Gemini", "Gemini group label")
    equal(agyGroupLabel("Claude and GPT models"), "Claude/GPT", "3P group label")
    equal(agyGroupLabel("Something New"), "Something New", "unknown group kept verbatim")
}

section("Gemini web — scraped from gemini.google.com/usage")
do {
    // Two meters on the page: current (5-hourly) then weekly.
    let json = #"{"used":[95,32],"block":"현재 사용량 95% 사용됨 주간 한도 32% 사용됨"}"#.data(using: .utf8)!
    let reading = try parseGeminiWebUsage(json, now: now)
    equal(reading.id, .gemini, "routed to the web Gemini provider")
    equal(reading.windows.count, 2, "both meters captured")
    equal(reading.windows[0].label, "5시간", "first meter is the short window")
    equal(reading.windows[0].usedPercent, 95.0, "current usage")
    equal(reading.windows[1].label, "주간", "second meter is weekly")
    equal(reading.windows[1].usedPercent, 32.0, "weekly usage")
    equal(reading.lowestRemainingPercent, 5.0, "binding window is the 5% one")
}

do {
    // Some accounts show only the weekly meter.
    let single = #"{"used":[32]}"#.data(using: .utf8)!
    let reading = try parseGeminiWebUsage(single, now: now)
    equal(reading.windows.count, 1, "single meter handled")
    equal(reading.windows[0].label, "주간", "single meter is weekly")
}

section("Severity thresholds (percent remaining -- less is worse)")
do {
    equal(severity(forRemaining: 21, warnBelow: 20, dangerBelow: 5), .normal, "plenty left")
    equal(severity(forRemaining: 20, warnBelow: 20, dangerBelow: 5), .warn, "at warn boundary")
    equal(severity(forRemaining: 6, warnBelow: 20, dangerBelow: 5), .warn, "between thresholds")
    equal(severity(forRemaining: 5, warnBelow: 20, dangerBelow: 5), .danger, "at danger boundary")
    equal(severity(forRemaining: 0, warnBelow: 20, dangerBelow: 5), .danger, "exhausted")
}

section("Used is stored, remaining is displayed")
do {
    let w = UsageWindow(label: "7일", usedPercent: 73, resetsAt: nil)
    equal(w.usedPercent, 73.0, "upstream value kept as-is")
    equal(w.remainingPercent, 27.0, "display value inverted")
    equal(UsageWindow(label: "x", usedPercent: 140, resetsAt: nil).remainingPercent, 0.0,
          "over-consumption clamps to nothing left")
    equal(UsageWindow(label: "x", usedPercent: -5, resetsAt: nil).remainingPercent, 100.0,
          "negative usage clamps to full")
}

section("Brand colours")
do {
    equal(ProviderID.claude.brandHex, "D97757", "Anthropic antique brass")
    equal(ProviderID.codex.brandHex, "10A37F", "OpenAI teal green")
    equal(ProviderID.gemini.brandHex, "3186FF", "Gemini blue")
    equal(ProviderID.antigravity.brandHex, ProviderID.gemini.brandHex,
          "Antigravity shares Gemini's blue, per request")
    equal(ProviderID.claude.shortLabel, "Claude", "distinct tags separate same-coloured providers")
    equal(ProviderID.antigravity.shortLabel, "agy", "Antigravity tag")
}

section("Menu bar composition")
do {
    let claude = ProviderReading(id: .claude, planLabel: "Pro", windows: [
        UsageWindow(label: "5시간", usedPercent: 6, resetsAt: nil),
        UsageWindow(label: "7일", usedPercent: 73, resetsAt: nil),
    ], fetchedAt: now)
    let chatgpt = ProviderReading(id: .codex, planLabel: "Pro", windows: [
        UsageWindow(label: "7일", usedPercent: 72, resetsAt: nil),
    ], fetchedAt: now)
    let gemini = ProviderReading(id: .gemini, planLabel: nil, windows: [
        UsageWindow(label: "주간", usedPercent: 0, resetsAt: nil),
    ], fetchedAt: now)

    let segments = barSegments(
        for: [.claude, .codex, .gemini],
        states: [.claude: .ok(claude), .codex: .ok(chatgpt), .gemini: .ok(gemini)],
        warnBelow: 20, dangerBelow: 5, now: now
    )
    equal(barPlainText(segments), "Claude 27% · GPT 28% · Gemini 100%", "bar shows what is left")

    // The provider tag carries the brand colour; the number carries the warning.
    equal(segments[0].style, .brand(.claude), "tag is brand-coloured")
    equal(segments[1].style, .severity(.normal), "number is severity-coloured")
    equal(segments[2].style, .plain, "separator is neutral")

    let two = barSegments(
        for: [.claude, .gemini],
        states: [.claude: .ok(claude), .gemini: .ok(gemini)],
        warnBelow: 20, dangerBelow: 5, now: now
    )
    equal(barPlainText(two), "Claude 27% · Gemini 100%", "hidden provider drops cleanly")

    // Stale readings keep the number but admit their age.
    let old = ProviderReading(id: .codex, planLabel: "Pro", windows: [
        UsageWindow(label: "7일", usedPercent: 72, resetsAt: nil),
    ], fetchedAt: now.addingTimeInterval(-2 * 86400))
    let stale = barSegments(
        for: [.codex],
        states: [.codex: .stale(old, reason: "401")],
        warnBelow: 20, dangerBelow: 5, now: now
    )
    equal(barPlainText(stale), "GPT 28%(2일 전)", "stale reading is labelled")

    let dead = barSegments(
        for: [.gemini],
        states: [.gemini: .unavailable(reason: "agy 없음")],
        warnBelow: 20, dangerBelow: 5, now: now
    )
    equal(barPlainText(dead), "Gemini –", "unavailable provider shows a dash")

    // Colour must track the emptiest window, not the first one.
    let hot = ProviderReading(id: .claude, planLabel: nil, windows: [
        UsageWindow(label: "5시간", usedPercent: 3, resetsAt: nil),
        UsageWindow(label: "7일", usedPercent: 96, resetsAt: nil),
    ], fetchedAt: now)
    let hotSegments = barSegments(for: [.claude], states: [.claude: .ok(hot)],
                                  warnBelow: 20, dangerBelow: 5, now: now)
    equal(barPlainText(hotSegments), "Claude 4%", "reports the emptiest window")
    equal(hotSegments[1].style, .severity(.danger), "emptiest window drives the colour")
}

section("Meters and relative time")
do {
    // Filled cells are fuel left, so an exhausted quota reads as an empty tank.
    equal(asciiMeter(remaining: 0), "░░░░░░░░░░", "nothing left")
    equal(asciiMeter(remaining: 27), "███░░░░░░░", "27% left")
    equal(asciiMeter(remaining: 100), "██████████", "untouched")
    equal(asciiMeter(remaining: 140), "██████████", "over-100 clamped")
    equal(asciiMeter(remaining: -5), "░░░░░░░░░░", "negative clamped")

    equal(koreanRelativeAge(from: now, to: now), "방금", "just now")
    equal(koreanRelativeAge(from: now.addingTimeInterval(-720), to: now), "12분 전", "minutes")
    equal(koreanRelativeAge(from: now.addingTimeInterval(-10800), to: now), "3시간 전", "hours")
    equal(koreanRelativeAge(from: now.addingTimeInterval(-172800), to: now), "2일 전", "days")

    equal(koreanTimeUntil(now.addingTimeInterval(2100), from: now), "35분 후", "minutes until")
    equal(koreanTimeUntil(now.addingTimeInterval(21600), from: now), "6시간 후", "hours until")
    equal(koreanTimeUntil(now.addingTimeInterval(4 * 86400), from: now), "4일 후", "days until")
    equal(koreanTimeUntil(now.addingTimeInterval(-50), from: now), "곧", "already past")
}

section("Malformed input is refused, not guessed")
do {
    check((try? parseClaudeUsage(Data("not json".utf8), planLabel: nil, now: now)) == nil,
          "garbage rejected")
    check((try? parseClaudeUsage(Data("{}".utf8), planLabel: nil, now: now)) == nil,
          "empty object has no usable window")
    check((try? parseChatGPTUsage(Data(#"{"plan_type":"pro"}"#.utf8), now: now)) == nil,
          "missing rate_limit rejected")
    check((try? parseAgyQuota(Data(#"{"command":{"data":{"groups":[]}}}"#.utf8), now: now)) == nil,
          "no groups rejected")
}

section("Gemini Chrome bridge — validated usage-only messages")
do {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let base: [String: Any] = [
        "version": 1, "status": "ok",
        "sourceURL": "https://gemini.google.com/u/0/usage",
        "account": "someone@example.com",
        "observedAt": formatter.string(from: now),
        "used": [12.5, 78.0], "labels": ["5시간", "주간"],
    ]
    func message(_ overrides: [String: Any] = [:]) -> Data {
        try! JSONSerialization.data(withJSONObject: base.merging(overrides) { _, replacement in replacement })
    }
    let report = try GeminiChromeBridge.validate(message(), now: now)
    equal(report.reading?.windows.count, 2, "Chrome bridge keeps both usage windows")
    equal(report.reading?.windows.map(\.label), ["5시간", "주간"], "Chrome bridge preserves window labels")
    equal(report.reading?.lowestRemainingPercent, 22, "Chrome usage is converted to remaining")
    equal(report.reading?.fetchedAt, now, "Chrome bridge keeps observation time")
    let reversed = try GeminiChromeBridge.validate(message(["labels": ["주간", "5시간"]]), now: now)
    equal(reversed.reading?.windows.first?.label, "주간", "labels do not depend on DOM order")
    let fallback = try GeminiChromeBridge.validate(message(["labels": ["", "bad\nlabel"]]), now: now)
    equal(fallback.reading?.windows.map(\.label), ["사용량", "사용량"], "unsafe or absent labels use neutral fallback")

    for badSource in ["http://gemini.google.com/usage", "https://gemini.google.com.evil.test/usage",
                      "https://gemini.google.com/app", "https://gemini.google.com/usageevil",
                      "https://gemini.google.com/u/other/usage", "https://user:secret@gemini.google.com/usage"] {
        check((try? GeminiChromeBridge.validate(message(["sourceURL": badSource]), now: now)) == nil,
              "Chrome bridge rejects source \(badSource)")
    }
    for badAccount in ["", "   ", "not-an-email", "a@b", "two accounts@example.com", "who@example.com\nx"] {
        check((try? GeminiChromeBridge.validate(message(["account": badAccount]), now: now)) == nil,
              "Chrome bridge requires a verified account for a successful reading")
    }
    // The extension decides which account to trust; the app only requires that
    // one was actually verified on the page.
    check((try? GeminiChromeBridge.validate(message(["account": "another.person@example.com"]), now: now)) != nil,
          "Chrome bridge accepts whichever account the extension verified")
    check((try? GeminiChromeBridge.validate(message(["status": "account_mismatch", "used": [], "labels": []]), now: now)) != nil,
          "Chrome bridge accepts a mismatch report that carries no numbers")
    check((try? GeminiChromeBridge.validate(message(["status": "made_up"]), now: now)) == nil,
          "Chrome bridge rejects unknown status")
    check((try? GeminiChromeBridge.validate(message(["version": 2]), now: now)) == nil,
          "Chrome bridge rejects unknown protocol version")
    let invalidUsage: [[Any]] = [[-1.0], [100.01], [], [1.0, 2.0, 3.0], ["NaN"], [true]]
    for badValues in invalidUsage {
        check((try? GeminiChromeBridge.validate(message(["used": badValues]), now: now)) == nil,
              "Chrome bridge rejects invalid percentage values")
    }
    check((try? GeminiChromeBridge.validate(message(["observedAt": formatter.string(from: now.addingTimeInterval(61))]), now: now)) == nil,
          "Chrome bridge rejects future observations")
    check((try? GeminiChromeBridge.validate(message(["observedAt": formatter.string(from: now.addingTimeInterval(-901))]), now: now)) == nil,
          "Chrome bridge rejects expired observations")
    check((try? GeminiChromeBridge.validate(message(["observedAt": "not a date"]), now: now)) == nil,
          "Chrome bridge rejects malformed observation time")
    let oversized = message() + Data(repeating: 32, count: GeminiChromeBridge.maximumMessageBytes)
    check((try? GeminiChromeBridge.validate(oversized, now: now)) == nil, "Chrome bridge bounds incoming message size")
    for status in ["login_required", "account_mismatch", "unavailable"] {
        let failed = try GeminiChromeBridge.validate(message(["status": status, "account": "", "used": [], "labels": []]), now: now)
        check(failed.reading == nil, "Chrome bridge error status \(status) cannot become a reading")
    }
}

section("Chrome installation — portable app path and private registration")
do {
    let fm = FileManager.default
    let scratch = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fm.removeItem(at: scratch) }
    let home = scratch.appendingPathComponent("Test User")
    let resources = scratch.appendingPathComponent("응용 프로그램/AIUsageBar.app/Contents/Resources")
    try fm.createDirectory(at: resources, withIntermediateDirectories: true)
    let host = resources.appendingPathComponent("gemini-native-host")
    check((try? ChromeInstallation.register(resources: resources, home: home)) == nil,
          "missing host refuses registration")
    try Data("#!/bin/sh\nexit 0\n".utf8).write(to: host)
    try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: host.path)
    try ChromeInstallation.register(resources: resources, home: home)
    let file = home.appendingPathComponent("Library/Application Support/Google/Chrome/NativeMessagingHosts/com.local.ai_usage_bar.gemini.json")
    let manifest = try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as! [String: Any]
    equal(manifest["path"] as? String, host.path, "registration uses actual app path including spaces and Korean")
    equal(manifest["allowed_origins"] as? [String], [GeminiChromeBridge.allowedExtensionOrigin], "only pinned extension allowed")
    let attributes = try fm.attributesOfItem(atPath: file.path)
    equal((attributes[.posixPermissions] as? NSNumber)?.intValue, 0o600, "registration is owner-only")
    let moved = scratch.appendingPathComponent("Moved.app/Contents/Resources")
    try fm.createDirectory(at: moved.deletingLastPathComponent(), withIntermediateDirectories: true)
    try fm.moveItem(at: resources, to: moved)
    try ChromeInstallation.register(resources: moved, home: home)
    let updated = try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as! [String: Any]
    equal(updated["path"] as? String, moved.appendingPathComponent("gemini-native-host").path,
          "reconnecting repairs registration after app move")
}

section("Web bridge — provider isolation, privacy and stale state")
do {
    equal(ProviderID.allCases.map(\.shortLabel), ["Claude", "GPT", "Gemini", "agy"], "requested order")
    equal(ProviderID(rawValue: "chatgpt"), .codex, "existing plan cache key survives the GPT label change")
    let f = ISO8601DateFormatter()
    let base: [String: Any] = ["version": 2, "provider": "codex", "status": "ok",
        "sourceURL": "https://chatgpt.com/settings/usage?tab=overview&private=discard",
        "observedAt": f.string(from: now), "used": [87], "labels": ["주간"], "email": "fixture@example.com"]
    func data(_ changes: [String: Any] = [:]) -> Data {
        try! JSONSerialization.data(withJSONObject: base.merging(changes) { _, replacement in replacement })
    }
    let r = try BrowserUsageBridge.validate(data(), now: now)
    equal(r.reading?.id, .codex, "web report retains the stable plan provider ID")
    equal(r.reading?.lowestRemainingPercent, 13, "observed web quota")
    for changes: [String: Any] in [["provider":"gpt"], ["provider":"claude"], ["used":[101]],
        ["used":[true]], ["labels":["private text"]], ["status":"disabled"],
        ["observedAt":f.string(from: now.addingTimeInterval(61))],
        ["observedAt":f.string(from: now.addingTimeInterval(-901))],
        ["sourceURL":"https://chatgpt.com/c/private"], ["sourceURL":"https://chatgpt.com.evil.test/settings/usage"]] {
        check((try? BrowserUsageBridge.validate(data(changes), now: now)) == nil, "bad web report rejected")
    }
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    try BrowserUsageBridge.save(r, in: folder)
    let saved = try String(contentsOf: BrowserUsageBridge.file(.codex, in: folder), encoding: .utf8)
    check(!saved.contains("fixture@example.com") && !saved.contains("private=discard"), "cache strips identity and query")
    let attrs = try FileManager.default.attributesOfItem(atPath: BrowserUsageBridge.file(.codex, in: folder).path)
    equal((attrs[.posixPermissions] as? NSNumber)?.intValue, 0o600, "web cache owner-only")
    check(BrowserUsageBridge.load(.claude, in: folder) == nil, "provider caches isolated")
    check(ProviderID(rawValue: "gpt") == nil, "unused GPT placeholder removed")
    equal(BrowserUsageBridge.state(.codex, now: now, in: folder).reading?.lowestRemainingPercent, 13, "fresh cache")
    check(BrowserUsageBridge.state(.codex, now: now.addingTimeInterval(901), in: folder).failureReason != nil, "old cache is explicitly stale")
    let disabled = try BrowserUsageBridge.validate(data(["status":"disabled", "used":[], "labels":[]]), now: now)
    try BrowserUsageBridge.save(disabled, in: folder)
    check(BrowserUsageBridge.state(.codex, now: now, in: folder).reading == nil, "disconnect clears old reading")
    let bar = barSegments(for: [.codex], states: [.codex:.ok(r.reading!)], warnBelow: 20, dangerBelow: 5, now: now)
    equal(barPlainText(bar), "GPT 13%", "GPT displays the observed plan allowance")
}

section("Bounded session log reads")
do {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    let suffix = "\n{\"rate_limits\":1}\n{\"rate_limits\":2}\n"
    try (String(repeating: "x", count: 2 * 1024 * 1024) + suffix).write(to: file, atomically: true, encoding: .utf8)
    let tail = try sessionLogTail(file, maximumBytes: 128)
    check(tail.utf8.count <= 128, "large log read is bounded")
    equal(tail, String(suffix.dropFirst()), "partial leading line discarded; newest events retained")
    try "whole line\n".write(to: file, atomically: true, encoding: .utf8)
    equal(try sessionLogTail(file, maximumBytes: 128), "whole line\n", "small complete file is preserved")
    equal(try sessionLogTail(file, maximumBytes: 0), "", "zero budget performs no read")
    try String(repeating: "x", count: 256).write(to: file, atomically: true, encoding: .utf8)
    equal(try sessionLogTail(file, maximumBytes: 128), "", "oversized partial event is not parsed")
}

section("Interface language — Korean and English")
do {
    equal(AppLanguage.resolve(preferredLanguages: ["ko-KR", "en-US"]), .korean, "Korean listed first")
    equal(AppLanguage.resolve(preferredLanguages: ["en-KR", "ko-KR"]), .english, "English listed first")
    equal(AppLanguage.resolve(preferredLanguages: ["ja-JP", "ko-KR"]), .korean, "first language the app has, not the first listed")
    equal(AppLanguage.resolve(preferredLanguages: ["fr-FR", "de-DE"]), .english, "other languages fall back to English")
    equal(AppLanguage.resolve(preferredLanguages: []), .english, "empty list falls back to English")
    equal(AppLanguage.resolve(preferredLanguages: ["ko"]), .korean, "bare language code")
    equal(AppLanguage.resolve(preferredLanguages: ["kok-IN", "en"]), .english, "a longer code starting with ko is not Korean")

    let window = UsageWindow(label: "5시간", usedPercent: 54, resetsAt: now.addingTimeInterval(21600))
    let old = ProviderReading(id: .codex, planLabel: "Pro", windows: [
        UsageWindow(label: "7일", usedPercent: 72, resetsAt: nil),
    ], fetchedAt: now.addingTimeInterval(-2 * 86400))
    let emptyFolder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

    equal(L("한", "en"), "한", "Korean interface picks the Korean string")
    equal(windowRowText(window, now: now), "  █████░░░░░  46% 남음   5시간 · 6시간 후 리셋", "Korean dropdown row")
    equal(staleNoteText(reason: "토큰 만료됨", fetchedAt: now.addingTimeInterval(-720), now: now),
          "토큰 만료됨 · 12분 전 기준", "Korean stale note")
    equal(refreshStatusText(lastRefresh: now, everyMinutes: 5, now: now), "방금 갱신 · 5분마다", "Korean status line")
    equal(ProviderID.codex.displayName, "GPT (플랜 사용량)", "Korean display name")
    equal(localizedWindowLabel("5시간"), "5시간", "Korean labels are shown as stored")

    AppLanguage.override = .english
    equal(L("한", "en"), "en", "English interface picks the English string")
    equal(ProviderID.codex.displayName, "GPT (plan usage)", "English display name")
    equal(ProviderID.gemini.displayName, "Gemini (web)", "English Gemini name")
    equal(ProviderID.allCases.map(\.shortLabel), ["Claude", "GPT", "Gemini", "agy"], "menu bar tags do not change with language")

    for (stored, shown) in [("5시간", "5-hour"), ("7일", "7-day"), ("1일", "1-day"), ("3시간", "3-hour"),
                            ("주간", "Weekly"), ("일간", "Daily"), ("월간", "Monthly"), ("한도", "Limit"),
                            ("사용량", "Usage"), ("Gemini", "Gemini"), ("Claude/GPT", "Claude/GPT")] {
        equal(localizedWindowLabel(stored), shown, "\(stored) is shown as \(shown)")
    }
    equal(localizedWindowLabel("5시간", language: .korean), "5시간", "explicit Korean keeps the stored label")

    equal(englishRelativeAge(from: now, to: now), "just now", "just now")
    equal(englishRelativeAge(from: now.addingTimeInterval(-720), to: now), "12m ago", "minutes ago")
    equal(englishRelativeAge(from: now.addingTimeInterval(-10800), to: now), "3h ago", "hours ago")
    equal(englishRelativeAge(from: now.addingTimeInterval(-172800), to: now), "2d ago", "days ago")
    equal(englishTimeUntil(now.addingTimeInterval(2100), from: now), "in 35m", "minutes until")
    equal(englishTimeUntil(now.addingTimeInterval(21600), from: now), "in 6h", "hours until")
    equal(englishTimeUntil(now.addingTimeInterval(4 * 86400), from: now), "in 4d", "days until")
    equal(englishTimeUntil(now.addingTimeInterval(-50), from: now), "soon", "already past")

    equal(windowRowText(window, now: now), "  █████░░░░░  46% left   5-hour · resets in 6h", "English dropdown row")
    equal(windowRowText(UsageWindow(label: "주간", usedPercent: 0, resetsAt: nil), now: now),
          "  ██████████ 100% left   Weekly", "English row without a reset time")
    equal(staleNoteText(reason: "Token expired", fetchedAt: now.addingTimeInterval(-720), now: now),
          "Token expired · as of 12m ago", "English stale note")
    equal(refreshStatusText(lastRefresh: now, everyMinutes: 5, now: now), "Updated just now · every 5 min", "English status line")
    let stale = barSegments(for: [.codex], states: [.codex: .stale(old, reason: "401")],
                            warnBelow: 20, dangerBelow: 5, now: now)
    equal(barPlainText(stale), "GPT 28%(2d ago)", "English stale reading in the menu bar")

    equal(FetchError.unauthorized.localizedDescription, "Token expired", "English fetch error")
    equal(FetchError.notSignedIn("Claude Code").localizedDescription, "No Claude Code login found", "English sign-in error")
    equal(ParseError.missing("rate_limit").localizedDescription, "Response is missing rate_limit", "English parse error")
    equal(BrowserUsageBridge.state(.claude, now: now, in: emptyFolder).failureReason,
          "Turn on Claude in the Chrome extension popup", "English web connection hint")

    // Stored labels and the extension protocol never change with the language.
    let web = try parseGeminiWebUsage(Data(#"{"used":[95,32]}"#.utf8), now: now)
    equal(web.windows.map(\.label), ["5시간", "주간"], "parsed labels stay in their stored form")
    let f = ISO8601DateFormatter()
    let report = try JSONSerialization.data(withJSONObject: ["version": 2, "provider": "claude", "status": "ok",
        "sourceURL": "https://claude.ai/settings/usage", "observedAt": f.string(from: now),
        "used": [20, 40], "labels": ["5시간", "주간"]] as [String: Any])
    let accepted = try BrowserUsageBridge.validate(report, now: now)
    equal(accepted.reading?.windows.map(\.label), ["5시간", "주간"], "extension labels are accepted unchanged")
    equal(accepted.reading?.planLabel, "Chrome web", "English source tag on web readings")

    AppLanguage.override = .korean
    equal(FetchError.unauthorized.localizedDescription, "토큰 만료됨", "switching back restores Korean")
    equal(accepted.reading?.planLabel, "Chrome 웹", "Korean source tag on web readings")
}

print("\n\(checks - failures)/\(checks) checks passed")
if failures > 0 {
    print("\(failures) FAILED")
    exit(1)
}
print("all green")
