"""Exercise the real panel views without sending media commands (PySide6/KDE)."""
import os
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlComponent, QQmlEngine
from PySide6.QtQuick import QQuickItem, QQuickWindow
from PySide6.QtTest import QTest

app = QGuiApplication([])
engine = QQmlEngine()
for name in ("i18nd", "i18nc", "i18n"):
    engine.globalObject().setProperty(name, engine.evaluate("(function(d,t){return t||d;})"))
ui = Path(__file__).resolve().parents[1] / "contents/ui"
window = QQuickWindow()
window.resize(420, 360)
window.show()
component = QQmlComponent(engine, QUrl.fromLocalFile(str(ui / "PanelPopup.qml")))
popup = component.create()
assert popup is not None, [error.toString() for error in component.errors()]
popup.setParentItem(window.contentItem())
popup.setProperty("lyricWindow", {"entries": [
    {"text": f"明日 {i}", "ruby": [{"text": "明日", "reading": "あした"},
                               {"text": f" {i}", "reading": ""}], "timestamp": i}
    for i in range(60)
]})
popup.setProperty("currentLyricIndex", 10)
popup.setProperty("opened", True)
QTest.qWait(100)
selector = popup.findChild(QQuickItem, "playerSelector")
assert selector is not None
assert popup.findChild(QQuickItem, "lyricList") is None
popup.setProperty("opened", False)
popup.prepareLyrics()
popup.setProperty("mode", "lyrics")
popup.setProperty("opened", True)
QTest.qWait(150)
lyrics = popup.findChild(QQuickItem, "lyricList")
assert lyrics is not None and lyrics.isVisible()
popup.setProperty("opened", False)
popup.setProperty("currentLyricIndex", 37)
QTest.qWait(60)
assert not lyrics.isVisible()
popup.setProperty("opened", True)
QTest.qWait(150)
assert popup.findChild(QQuickItem, "lyricList") is lyrics
assert popup.findChild(QQuickItem, "popupLyrics").property("currentLyricIndex") == 37
popup.setProperty("mode", "media")
assert popup.findChild(QQuickItem, "playerSelector") is selector
popup.setProperty("lyricWindow", {"entries": [{"text": "Next song"}]})
QTest.qWait(60)
assert popup.findChild(QQuickItem, "lyricList") is None
window.close()
print("Panel: lazy lyrics, control and lyric reuse, current line and track eviction passed")
