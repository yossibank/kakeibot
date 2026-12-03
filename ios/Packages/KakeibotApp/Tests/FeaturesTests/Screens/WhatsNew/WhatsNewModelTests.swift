import FeatureModels
import Testing

@MainActor
struct WhatsNewModelTests {
    @Test
    func showsChosenVersion() {
        let model = WhatsNewModel(seenVersion: nil, version: "1.2.0", versions: Self.versions)

        model.choose("1.1.0")

        #expect(model.state.fields.version == "1.1.0")
        #expect(model.output.version == "1.1.0")
    }

    @Test
    func showsLatestReleaseForUnknownVersion() {
        let model = WhatsNewModel(seenVersion: nil, version: "0.0.0", versions: Self.versions)

        #expect(model.output.version == "1.2.0")
    }

    @Test
    func marksReleasesNewerThanSeenVersion() {
        let model = WhatsNewModel(seenVersion: "1.1.0", version: "1.2.0", versions: Self.versions)

        #expect(model.output.isNew("1.2.0"))
        #expect(!model.output.isNew("1.1.0"))
    }
}

private extension WhatsNewModelTests {
    static let versions = ["1.2.0", "1.1.0"]
}
