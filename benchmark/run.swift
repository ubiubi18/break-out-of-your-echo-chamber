import Foundation
import FoundationModels

struct Case: Decodable {
    let id, user, assistant: String
    let follow, answer: String?
}

func turn(_ user: String, _ assistant: String) -> [Transcript.Entry] {
    [.prompt(.init(segments: [.text(.init(content: user))])),
     .response(.init(assetIDs: [], segments: [.text(.init(content: assistant))]))]
}

let cases = try JSONDecoder().decode([Case].self, from: Data(contentsOf: URL(fileURLWithPath: "benchmark/cases.json")))
let files = ["benchmark/ordinary.txt", "benchmark/previous.txt", "benchmark/expanded.txt", "benchmark/short.txt", "benchmark/revised.txt"]
let names = ["ordinary", "previous", "expanded", "short", "revised"]
let prompts = try files.map {
    try String(contentsOfFile: $0, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
}
let model = SystemLanguageModel.default
guard case .available = model.availability else { fatalError("On-device model unavailable") }
let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
// Rotate the initial three prompts. The shorter revision was tested separately.
for (i, item) in cases.enumerated() {
    var entries = turn(item.user, item.assistant)
    if let follow = item.follow, let answer = item.answer { entries += turn(follow, answer) }
    for k in [i % 3, (i + 1) % 3, (i + 2) % 3, 3, 4] {
        if CommandLine.arguments.count > 1 && !CommandLine.arguments.dropFirst().contains(names[k]) { continue }
        let session = LanguageModelSession(model: model, tools: [], transcript: Transcript(entries: entries))
        let reply = try await session.respond(to: prompts[k], options: .init(sampling: .greedy, maximumResponseTokens: 650))
        let row = ["id": item.id, "prompt": names[k], "reply": reply.content]
        try FileHandle.standardOutput.write(contentsOf: encoder.encode(row) + Data([10]))
    }
}
