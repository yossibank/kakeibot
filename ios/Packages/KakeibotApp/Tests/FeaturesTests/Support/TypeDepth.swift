enum TypeDepth {
    static func measure(_ value: some Any) -> Int {
        var current = 0
        var deepest = 0

        for character in _typeName(type(of: value)) {
            switch character {
            case "<", "(":
                current += 1
                deepest = max(deepest, current)

            case ">", ")":
                current -= 1

            default:
                break
            }
        }

        return deepest
    }
}
