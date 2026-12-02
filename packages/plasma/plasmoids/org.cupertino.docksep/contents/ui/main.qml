import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    readonly property bool vertical: Plasmoid.formFactor === 3
    Plasmoid.backgroundHints: "NoBackground"
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: vertical ? -1 : 13
        Layout.maximumWidth: vertical ? -1 : 13
        Layout.minimumHeight: vertical ? 13 : -1
        Layout.maximumHeight: vertical ? 13 : -1
        Rectangle {
            anchors.centerIn: parent
            width: vertical ? parent.width * 0.62 : 1
            height: vertical ? 1 : parent.height * 0.62
            color: Kirigami.Theme.textColor
            opacity: 0.22
        }
    }
}
