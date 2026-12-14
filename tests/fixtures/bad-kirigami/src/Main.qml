import QtQuick
import QtQuick.Controls.Material
import org.kde.kirigami 2.20 as Kirigami

Kirigami.ApplicationWindow {
    title: "Main Window"
    pageStack.initialPage: Kirigami.Page {
        mainAction: Kirigami.Action { text: "Add..."; icon.name: "trash-symbolic" }
        Rectangle {
            color: "#3daee9"
            anchors.margins: 12
            Text { text: "Hello" }
            Button {
                checkable: true
                text: qsTr("Toggle")
                icon.name: "mail-attachment-symbollic"
                Shortcut { sequence: "Meta+X" }
            }
        }
    }
}
// extra rule fixtures (never run)
Item {
    implicitWidth: 240
    Layout.preferredHeight: 48
    Label { text: "x"; font.family: "monospace" }
    Label { text: "Step"; font.pixelSize: 24; font.bold: true }
    Label { text: "dim"; opacity: 0.6 }
    Rectangle { color: "#112233" } // lint-ignore: color fixture (must be suppressed)
    Button { text: i18nc("@action:button", "open the file now") }
}
Controls.Label {
    text: "Multi-line heading"
    font.pointSize: 18
}
