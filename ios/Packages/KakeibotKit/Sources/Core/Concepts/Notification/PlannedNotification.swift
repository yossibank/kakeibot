import Foundation

public struct PlannedNotification: Hashable, Sendable {
    public let key: String
    public let date: LocalDate
    public let time: ReminderTime
    public let title: String
    public let body: String
    public let route: Route

    public init(
        key: String,
        date: LocalDate,
        time: ReminderTime,
        title: String,
        body: String,
        route: Route
    ) {
        self.key = key
        self.date = date
        self.time = time
        self.title = title
        self.body = body
        self.route = route
    }
}

public extension PlannedNotification {
    enum Route: Hashable, Sendable {
        case home
        case entry(LocalDate)
        case recurring(Recurring.ID)
        case template(EntryTemplate.ID)
        case newTemplate
        case receipt
        case pro

        public init?(link: String) {
            switch link {
            case "home":
                self = .home
                return

            case "new-template":
                self = .newTemplate
                return

            case "receipt":
                self = .receipt
                return

            case "pro":
                self = .pro
                return

            default:
                break
            }

            let parts = link.split(separator: "/", maxSplits: 1).map(String.init)

            guard parts.count == 2 else {
                return nil
            }

            switch parts[0] {
            case "entry":
                guard let date = LocalDate(parts[1]) else {
                    return nil
                }

                self = .entry(date)

            case "recurring":
                guard let id = Recurring.ID(parts[1]) else {
                    return nil
                }

                self = .recurring(id)

            case "template":
                guard let id = EntryTemplate.ID(parts[1]) else {
                    return nil
                }

                self = .template(id)

            default:
                return nil
            }
        }
    }
}

public extension PlannedNotification {
    var identifier: String {
        [key, date.description, time.description, title, body].joined(separator: "|")
    }
}

public extension PlannedNotification.Route {
    var link: String {
        switch self {
        case .home: "home"
        case let .entry(date): "entry/\(date)"
        case let .recurring(id): "recurring/\(id)"
        case let .template(id): "template/\(id)"
        case .newTemplate: "new-template"
        case .receipt: "receipt"
        case .pro: "pro"
        }
    }

    var url: URL? {
        URL(string: "\(Self.scheme)://\(link)")
    }

    init?(url: URL) {
        guard url.scheme == Self.scheme else {
            return nil
        }

        let host = url.host() ?? ""
        let link = host + url.path()

        self.init(link: link)
    }
}

private extension PlannedNotification.Route {
    static let scheme = "kakeibot"
}
