import Foundation
import StateCheckKit

@main
enum StateCheckCommand {
    static func main() {
        let root = CommandLine.arguments.dropFirst().first ?? "."
        let findings = StateChecker(root: root).findings()

        for finding in findings {
            print(finding.text)
        }

        exit(findings.isEmpty ? 0 : 1)
    }
}
