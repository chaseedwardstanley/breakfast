#!/usr/bin/env python3

import os
from pathlib import Path
import sys

# Set this before Qt starts, so PyCharm and Terminal behave the same way.
os.environ.setdefault("QT_QUICK_BACKEND", "software")

from PyQt6.QtCore import QUrl
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine


def main():
    project = Path(__file__).resolve().parent
    scene = project / "Main.qml"
    plugin_imports = (
        Path.home() / "Downloads" / "RiveQtQuickPlugin"
        / "cmake-build-debug" / "binary"
    )

    if not scene.is_file():
        sys.exit(f"Missing scene: {scene}")

    if not (plugin_imports / "RiveQtQuickPlugin" / "qmldir").is_file():
        sys.exit(f"Rive QML module not found in: {plugin_imports}")

    app = QGuiApplication([sys.argv[0]])
    engine = QQmlApplicationEngine()
    engine.addImportPath(str(plugin_imports))
    engine.rootContext().setContextProperty("sceneDirectory", str(project))
    engine.load(QUrl.fromLocalFile(str(scene)))

    if not engine.rootObjects():
        return 1

    return app.exec()


if __name__ == "__main__":
    sys.exit(main())