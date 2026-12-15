import Foundation

public extension ContactMessage {
    static let formAddress = "https://docs.google.com/forms/d/e/1FAIpQLSekvR-ZF6d760pAkQmw4lDToo8P5C8mJPYBGQbPRHMx3hH8gg/formResponse"

    var formItems: [URLQueryItem] {
        [
            URLQueryItem(name: FormEntry.kind, value: kind.formValue),
            URLQueryItem(name: FormEntry.body, value: body),
            URLQueryItem(name: FormEntry.model, value: device.model),
            URLQueryItem(name: FormEntry.system, value: device.system),
            URLQueryItem(name: FormEntry.app, value: device.app),
            URLQueryItem(name: FormEntry.email, value: email)
        ]
    }

    var formBody: Data {
        var components = URLComponents()

        components.queryItems = formItems

        let query = components.percentEncodedQuery ?? ""

        return Data(query.replacingOccurrences(of: "+", with: "%2B").utf8)
    }
}

private enum FormEntry {
    static let kind = "entry.1974137174"
    static let body = "entry.1598759346"
    static let model = "entry.1282978121"
    static let system = "entry.885969465"
    static let app = "entry.1211808836"
    static let email = "entry.304834331"
}
