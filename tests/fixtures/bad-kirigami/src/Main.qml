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
