import Foundation

// Shared by the app AND the widget extension.
// Quotes are written in English on purpose: most script fonts have no glyphs for ă â î ș ț.
// Add your own lines to any list below (keep a comma after every line except the last).

enum QuoteTopic: String, CaseIterable, Identifiable {
    case discipline, gym, tech

    var id: String { rawValue }

    var title: String {
        switch self {
        case .discipline: return "Discipline"
        case .gym: return "Gym"
        case .tech: return "Tech"
        }
    }
}

struct Quote: Identifiable, Hashable {
    let text: String
    let topic: QuoteTopic
    var id: String { text }
}

enum QuoteLibrary {
    static let discipline: [Quote] = [
        "Do it tired. Do it bored. Do it anyway.",
        "Motivation starts the fire. Discipline keeps it burning.",
        "Small promises kept every day build an unbreakable self.",
        "Consistency is quiet, and it wins loudly.",
        "Be the person who shows up when it is inconvenient.",
        "Today's discipline is tomorrow's freedom.",
        "Decide once. Then simply begin.",
        "Comfort is a slow goodbye to who you could be.",
        "Every rep, every page, every line: they all count.",
        "Your future self is watching what you do today.",
        "Stay patient, stay hungry, stay steady.",
        "Excuses are heavy. Excellence is lighter than you think.",
        "Discipline is a love letter to your future self.",
        "The mood will pass. The result will stay.",
        "Boredom is the toll road to mastery.",
        "Motivation is weather. Discipline is the roof.",
        "Make it so routine that quitting feels strange.",
        "You are always rehearsing who you will become.",
        "Raise your standards quietly, then keep them.",
        "Say less. Repeat more.",
        "Pay the small price now, or the big one later.",
        "A promise to yourself is the first one worth keeping."
    ].map { Quote(text: $0, topic: .discipline) }

    static let gym: [Quote] = [
        "The iron does not care about your mood. Lift anyway.",
        "Earn your day under the bar.",
        "Strong is built one honest set at a time.",
        "Sweat now, shine later.",
        "Progress is quiet: one more rep, one more pound.",
        "Train like the person you are becoming.",
        "The last rep is where the change begins.",
        "Show up, warm up, lift up.",
        "Your body keeps every promise you make to it.",
        "Rest is part of the plan. Quitting is not.",
        "Forge the body your goals deserve.",
        "Heavy weight, calm mind.",
        "The bar tells the truth when everyone else is polite.",
        "Muscle is just patience that learned to lift.",
        "You are one stubborn set away from a different body.",
        "Chalk, silence, one more rep.",
        "Strength is a debt the body repays with interest.",
        "Respect the empty bar. It taught everyone before you.",
        "The gym is the only place where heavy is a compliment.",
        "Your best set is the one after you wanted to stop.",
        "Recovery is where the work turns into you.",
        "First you attend. Then you belong. Then you lead."
    ].map { Quote(text: $0, topic: .gym) }

    static let tech: [Quote] = [
        "Ship it, learn from it, make it better.",
        "Great software is small improvements, compounded.",
        "Debug with patience. Build with courage.",
        "Code is thinking made visible.",
        "Simple systems survive. Clever ones get rewritten.",
        "Every expert was once stuck on a bug at midnight.",
        "Build the thing you wish existed.",
        "Curiosity compiles faster than fear.",
        "Automate the boring so you can create the brilliant.",
        "Read the error. The answer is usually in there.",
        "Ideas are cheap. Shipped products are priceless.",
        "Learn in public, build in focus, launch with confidence.",
        "Behind every elegant app is a graveyard of deleted code.",
        "A good bug report is a small act of kindness.",
        "Worlds are built from tiny commits.",
        "Reliable is the most underrated feature.",
        "The best line of code is the one you never had to write.",
        "Naming things is hard because thinking is hard.",
        "Every millisecond is a vote on whether users stay.",
        "Design is how it feels when everything just works.",
        "Today's side project is tomorrow's unfair advantage.",
        "The cursor blinks. It is waiting for you to be brave."
    ].map { Quote(text: $0, topic: .tech) }

    /// All quotes, interleaved so categories alternate.
    static let all: [Quote] = {
        var result: [Quote] = []
        let count = max(discipline.count, gym.count, tech.count)
        for i in 0..<count {
            if i < discipline.count { result.append(discipline[i]) }
            if i < gym.count { result.append(gym[i]) }
            if i < tech.count { result.append(tech[i]) }
        }
        return result
    }()

    static func pool(for topic: QuoteTopic?) -> [Quote] {
        switch topic {
        case .none: return all
        case .some(.discipline): return discipline
        case .some(.gym): return gym
        case .some(.tech): return tech
        }
    }

    /// Deterministic: every widget shows the same quote for the same time slot.
    static func quote(at date: Date, topic: QuoteTopic?, hoursPerQuote: Int = 2) -> Quote {
        let list = pool(for: topic)
        let slot = Int(date.timeIntervalSince1970) / (3600 * hoursPerQuote)
        return list[slot % list.count]
    }

    static func random(topic: QuoteTopic?, excluding current: Quote? = nil) -> Quote {
        let list = pool(for: topic).filter { $0 != current }
        return list.randomElement() ?? all[0]
    }
}

