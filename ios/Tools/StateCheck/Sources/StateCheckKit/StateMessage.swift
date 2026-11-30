public enum StateMessage {
    public static let notice = "知らせは State の直下に置かず、notices に置く"
    public static let shown = "Shown は State の直下に置かず、presented に置く"
    public static let submodel = "中に持つモデルと AmountCalculator は、State の直下に置かず、submodels に置く"
    public static let bare = "裸の値は State の直下に置かない（input・output・presented・fields・値の型へ）"
    public static let unknown = "State の直下には、枠と振る舞いを持つ値の型だけを置く（input・output・presented・fields へ）"
    public static let writable = "State の直下の public var は、書けるのをモデルだけにする（private(set) か internal(set)）"
    public static let structState = "State は struct にせず、@Observable の class にする"
    public static let namedState = "State の型は、モデルの入れ子の State にする（共通の枠は StateTypes.sharedStates に足す）"
    public static let function = "State に関数を置かない。値を変える処理は、モデルの関数に置く"
    public static let handle = "動いている Task と Job は Input に置かない（モデルの Runtime へ）"
    public static let mark = "実行中の印と、走らせ直すための印は Input に置かない（task の鍵か、State の値の型へ）"
    public static let ignored = "@ObservationIgnored の値は Input に置かない（外から来ない値は Runtime か State の値の型へ）"
}
