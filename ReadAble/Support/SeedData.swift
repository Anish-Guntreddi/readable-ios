import Foundation
import SwiftData

/// Seeds two original articles so the reader is demoable on first launch.
enum SeedData {
    static let seededKey = "didSeedSampleData"

    @discardableResult
    static func seedIfNeeded(context: ModelContext, defaults: UserDefaults = .standard) -> Bool {
        guard !defaults.bool(forKey: seededKey) else { return false }
        let existing = (try? context.fetchCount(FetchDescriptor<Document>())) ?? 0
        guard existing == 0 else {
            defaults.set(true, forKey: seededKey)
            return false
        }
        seed(context: context)
        defaults.set(true, forKey: seededKey)
        return true
    }

    static func seed(context: ModelContext) {
        context.insert(Document(title: "Why Cities Hum", content: """
        Stand on any downtown corner at dusk and close your eyes. Beneath the obvious sounds — traffic, voices, a distant siren — there is a low, continuous hum, as if the city itself were breathing.

        That hum is not one sound but thousands. Ventilation systems exhale through rooftop fans. Substations convert and carry current with a faint sixty-hertz drone. Refrigeration compressors cycle behind restaurant walls. Each source is unremarkable alone; together they form an acoustic floor that never quite reaches silence.

        Acousticians call this the urban background level, and it has been rising for a century. The first systematic measurements, taken in the 1920s with vacuum-tube meters hauled around on carts, already worried public health officials. They blamed streetcars and elevated trains. The streetcars are mostly gone; the hum remains.

        What is remarkable is how thoroughly we stop hearing it. The auditory system is an instrument tuned for change, not constancy. A sound that never varies is gradually edited out of awareness, the way you stop feeling the weight of a watch on your wrist. Visitors from quiet places notice what residents cannot.

        There are costs to this adaptation. Studies of classrooms near flight paths show measurable effects on reading development, even when the children report not noticing the planes. The body keeps a ledger the conscious mind never reads.

        Yet the hum also carries information. Engineers listen to it deliberately: a transformer that changes pitch is asking for maintenance, and a water main's resonance shifts before it fails. There are researchers who treat the city's drone the way cardiologists treat a heartbeat — as a diagnostic signal, full of murmurs and arrhythmias.

        Some cities are now mapping their soundscapes block by block, not to silence them but to shape them. A park placed to baffle a highway. A fountain whose splash masks a loading dock. The goal is not quiet, exactly, but a hum worth living inside.

        The next time you walk home at night, try to hear it again — the layered, patient sound of everything working at once. It is the closest thing a city has to a voice, and it is speaking constantly.
        """))

        context.insert(Document(title: "A Short Guide to Reading Slowly", content: """
        Somewhere along the way, reading acquired a speedometer. Apps count pages per hour, summaries promise books in fifteen minutes, and finishing fast is treated as finishing well.

        Slow reading is the deliberate refusal of that bargain. It is not about moving your eyes lazily; it is about letting the text set the pace instead of the clock.

        Start by choosing less. One essay read twice teaches more than three read once, because the second pass is where structure becomes visible. The first reading asks what the author says. The second asks how, and why in that order.

        Read with your ears. Subvocalizing — hearing the words in your head — is often labeled a defect to be trained away. For difficult prose it is a feature. Rhythm carries meaning, and sentences that resist you at silent speed often unlock when heard.

        Keep a pencil nearby, or its digital equivalent. Marking a passage is less about finding it later and more about the small act of judgment it requires now: this matters, this connects, this is wrong. Annotation turns reading from reception into conversation.

        Expect boredom and stay seated. The urge to check something, anything, arrives on schedule about ten minutes in. It passes. On the far side of that restlessness is the absorbed state that made you love reading in the first place.

        Finally, retell what you read. To a friend, a notebook, or the empty kitchen. Memory is built at the moment of retrieval, not the moment of intake, and a paragraph you can retell is a paragraph you actually read.

        None of this is efficient, and that is the point. The slow reader trades coverage for contact. Books are one of the few technologies that still permit that trade, which is reason enough to make it.
        """))

        try? context.save()
    }
}
