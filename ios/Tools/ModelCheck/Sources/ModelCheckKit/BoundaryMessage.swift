public enum BoundaryMessage {
    public static let chain = "画面は state の先を 3 段より深く読み書きしない（モデルの関数か output に置く）"
    public static let task = "モデルの Task は runtime に持つ（runtime.x = Task、その場で await、Task を返す関数のどれか）"
}
