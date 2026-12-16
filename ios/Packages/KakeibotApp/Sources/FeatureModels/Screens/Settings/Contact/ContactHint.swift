import Core

enum ContactHint {
    static let text = "内容を書くと送信できます"
    static let overLimit = "\(ContactMessage.maxLength.formatted()) 文字以内にすると送信できます"
    static let email = "メールアドレスを入力すると送信できます"
    static let invalidEmail = "メールアドレスを直すと送信できます"
}
