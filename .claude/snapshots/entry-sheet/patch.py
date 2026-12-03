import pathlib
import re
import runpy
import sys

root = pathlib.Path(__file__).resolve().parents[3]

runpy.run_path(str(root / "scripts" / "snapshot-scroll.py"), run_name="__main__")

sources = pathlib.Path(sys.argv[1]) / "Sources"

helper = sources / "DesignSystem" / "SnapshotScroll.swift"
text = helper.read_text(encoding="utf-8")
fitted = """            content
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxHeight: .infinity, alignment: .top)"""
anchored = """            ViewThatFits(in: .vertical) {
                content
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxHeight: .infinity, alignment: .top)

                Color.clear
                    .frame(maxHeight: .infinity)
                    .overlay(alignment: anchor == .bottom ? .bottom : .top) {
                        content
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .clipped()
            }"""
assert fitted in text
text = text.replace(fitted, anchored)
text = text.replace(
    "    let content: Content\n",
    "    let content: Content\n\n    @Environment(\\.snapshotScrollAnchor) private var anchor\n",
    1,
)
text += """
public extension EnvironmentValues {
    @Entry var snapshotScrollAnchor: UnitPoint = .top
}
"""
helper.write_text(text, encoding="utf-8")

sheet = sources / "Features" / "Screens" / "Entry" / "Sheet" / "EntryItemSheet+Receipt.swift"
text = sheet.read_text(encoding="utf-8")
text, count = re.subn(r"\.defaultScrollAnchor\(([^\n]+)\)\n", r".environment(\\.snapshotScrollAnchor, \1)\n", text)
assert count == 1
sheet.write_text(text, encoding="utf-8")
