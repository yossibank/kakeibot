import Foundation
import ModelCheckKit

@main
enum ModelCheckCommand {
    static func main() {
        let root = CommandLine.arguments.dropFirst().first ?? "."
        let findings = ModelChecker(root: root).findings()

        for finding in findings {
            print(finding.text)
        }

        exit(findings.isEmpty ? 0 : 1)
    }
}
