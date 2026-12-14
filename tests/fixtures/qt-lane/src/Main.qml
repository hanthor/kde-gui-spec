import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    title: qsTr("Installer")
    ListModel { ListElement { name: qsTr("English") } }
    Kirigami.Page {
        Controls.Label { text: qsTr("Hello") ; font.family: Kirigami.Theme.fixedWidthFont.family }
        // a scanner needs a white plate in every color scheme
        Rectangle { color: "white" } // lint-ignore: color QR plate
        Rectangle {
            // lint-ignore: color QR plate (previous-line form)
            color: "#ffffff"
        }
        Kirigami.Heading { text: qsTr("Step"); level: 1 }
    }
}
