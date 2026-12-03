import Foundation
import ModelCheckKit
import Testing

struct BoundaryCheckerTests {
    @Test
    func 正しい画面とモデルは通す() {
        #expect(chains().isEmpty)
        #expect(tasks().isEmpty)
    }

    @Test(arguments: BoundaryCase.view)
    func 画面がstateを読む深さを見る(_ check: BoundaryCase) {
        let found = chains(check.member)

        #expect(found.map(\.message) == [BoundaryMessage.chain], "\(check.name)")
        #expect(found.map(\.name) == [check.chain], "\(check.name)")
    }

    @Test(arguments: BoundaryCase.model)
    func モデルのTaskの持ち主を見る(_ check: BoundaryCase) {
        let found = tasks(check.member)

        #expect(found.map(\.message) == [BoundaryMessage.task], "\(check.name)")
        #expect(found.map(\.name) == [check.chain], "\(check.name)")
    }

    @Test
    func 許す一覧のファイルは数だけ通す() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let allowed = try #require(BoundaryChecker.allowedTasks.keys.sorted().first)
        let member = "    func hop() {\n        Task {}\n        Task {}\n    }"

        defer {
            try? FileManager.default.removeItem(at: root)
        }

        try write(
            Self.view,
            to: root,
            folders: BoundaryChecker.viewFolders,
            name: "EntryView.swift"
        )
        try write(
            Self.model.replacingOccurrences(of: "//MODEL", with: member),
            to: root,
            path: allowed
        )

        let texts = BoundaryChecker(root: root.path).findings().map(\.text)

        #expect(texts == ["\(allowed):33: error: \(BoundaryMessage.task): Task"])
    }

    @Test
    func ファイルの無いフォルダは止める() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let found = BoundaryChecker(root: root.path).findings()

        #expect(found.map(\.path) == BoundaryChecker.viewFolders + [BoundaryChecker.modelFolder])
        #expect(Set(found.map(\.message)) == [CheckMessage.empty])
    }
}

private extension BoundaryCheckerTests {
    static let view = """
    struct EntryView: View {
        let model: EntryModel

        var body: some View {
            Text(model.state.fields.memo.trimmed)
                .onTapGesture {
                    model.state.presented.sheet.show(.offer(.share))
                }
            Text("model.state.a.b.c.d")
            // model.state.a.b.c.d
            Text(model.output.summary.total.text.trimmed)
            Text(row[keyPath: \\.state.fields.memo.trimmed.count])
    //VIEW
        }
    }
    """

    static let model = """
    final class EntryModel {
        let runtime = Runtime()

        func listen() {
            runtime.listening = Task { [weak self] in
                await self?.read()
            }
        }

        func export() async -> Data {
            await Task.detached {
                Data()
            }.value
        }

        @discardableResult
        func save(
            _ draft: Draft
        ) -> Task<Void, Never> {
            Task {
                await store(draft)
            }
        }

        func wait() async throws {
            try await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else {
                return
            }
        }
    //MODEL
    }
    """

    func chains(_ member: String = "") -> [CheckFinding] {
        BoundaryChecker.chainFindings(
            in: Self.view.replacingOccurrences(of: "//VIEW", with: member),
            path: "EntryView.swift"
        )
    }

    func tasks(_ member: String = "") -> [CheckFinding] {
        BoundaryChecker.taskFindings(
            in: Self.model.replacingOccurrences(of: "//MODEL", with: member),
            path: "EntryModel.swift"
        )
    }

    func write(
        _ source: String,
        to root: URL,
        folders: [String],
        name: String
    ) throws {
        for folder in folders {
            try write(source, to: root, path: "\(folder)/\(name)")
        }
    }

    func write(
        _ source: String,
        to root: URL,
        path: String
    ) throws {
        let file = root.appendingPathComponent(path)

        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        try source.write(to: file, atomically: true, encoding: .utf8)
    }
}
