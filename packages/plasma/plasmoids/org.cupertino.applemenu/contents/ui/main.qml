import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    fullRepresentation: Item {}
    Plasmoid.icon: "start-here-symbolic"
    toolTipMainText: ""

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
        function run(cmd) { connectSource(cmd) }
    }

    readonly property string q: "qdbus-qt6 "

    PlasmaExtras.Menu {
        id: menu
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup

        PlasmaExtras.MenuItem { text: i18n("About This Computer"); onClicked: exec.run("kinfocenter") }
        PlasmaExtras.MenuItem { separator: true }
        PlasmaExtras.MenuItem { text: i18n("System Settings…"); onClicked: exec.run("systemsettings") }
        PlasmaExtras.MenuItem { text: i18n("App Store…"); onClicked: exec.run("plasma-discover") }
        PlasmaExtras.MenuItem { separator: true }
        PlasmaExtras.MenuItem { text: i18n("Force Quit…"); onClicked: exec.run(root.q + "org.kde.KWin /KWin org.kde.KWin.killWindow") }
        PlasmaExtras.MenuItem { separator: true }
        PlasmaExtras.MenuItem { text: i18n("Sleep"); onClicked: exec.run("systemctl suspend") }
        PlasmaExtras.MenuItem { text: i18n("Restart…"); onClicked: exec.run(root.q + "org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt.promptReboot") }
        PlasmaExtras.MenuItem { text: i18n("Shut Down…"); onClicked: exec.run(root.q + "org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt.promptShutDown") }
        PlasmaExtras.MenuItem { separator: true }
        PlasmaExtras.MenuItem { text: i18n("Lock Screen"); onClicked: exec.run("loginctl lock-session") }
        PlasmaExtras.MenuItem { text: i18n("Log Out…"); onClicked: exec.run(root.q + "org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt.promptLogout") }
    }

    compactRepresentation: MouseArea {
        id: button
        Layout.minimumWidth: Kirigami.Units.iconSizes.small + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        hoverEnabled: true
        onClicked: {
            menu.visualParent = button
            menu.openRelative()
        }
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.round(Kirigami.Units.iconSizes.small * 1.05)
            height: width
            source: Plasmoid.icon
            active: button.containsMouse
        }
    }
}
