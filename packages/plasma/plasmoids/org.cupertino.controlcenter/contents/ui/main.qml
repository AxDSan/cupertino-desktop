import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.private.volume as Vol
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    // ---- tokens ------------------------------------------------------------
    readonly property bool dark: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark
    readonly property color textPrimary: dark ? "#ECEDEF" : "#1F2328"
    readonly property color textSecondary: dark ? "#A1A6AF" : "#6B7280"
    readonly property color cardFill: dark ? "#222326" : Qt.rgba(1, 1, 1, 0.8)
    readonly property color tileFill: dark ? "#2A2C30" : Qt.rgba(1, 1, 1, 0.75)
    readonly property color tileStroke: dark ? "#2F3237" : Qt.rgba(0, 0, 0, 0.07)
    readonly property color iconOff: dark ? "#4A4D53" : "#C9CDD4"
    readonly property color accentTop: dark ? "#5A93F7" : "#4D8AF7"
    readonly property color accentBottom: dark ? "#3B7BF0" : "#2F6FEB"
    readonly property color trackColor: dark ? "#3A3D43" : "#E4E6EA"
    readonly property color sliderFill: dark ? "#5A5E66" : "#FFFFFF"
    readonly property color sliderEdge: dark ? "#4A4D53" : "#E3E5E9"

    // ---- kit glyph paths (24-unit grid, stroke 1.75) -----------------------
    readonly property var icWifi: [
        { d: "M2.5 9.5a13.5 13.5 0 0 1 19 0" },
        { d: "M5.5 13a9 9 0 0 1 13 0" },
        { d: "M8.8 16.3a4.5 4.5 0 0 1 6.4 0" },
        { d: "M10.85 19.4a1.15 1.15 0 1 0 2.3 0a1.15 1.15 0 1 0-2.3 0", fill: true }
    ]
    readonly property var icMoon: [{ d: "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z" }]
    readonly property var icDisplay: [
        { d: "M3 4h18v12.5H3z" },
        { d: "M8.5 20.5h7M12 16.5v4" }
    ]
    readonly property var icSun: [{ d: "M8.5 12a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4" }]
    readonly property var icSpeaker: [
        { d: "M4 9.5h3l4.5-4v13l-4.5-4H4z" },
        { d: "M15.5 9a4 4 0 0 1 0 6M18 6.5a7.5 7.5 0 0 1 0 11" }
    ]
    readonly property var icSpeakerLow: [
        { d: "M4 9.5h3l4.5-4v13l-4.5-4H4z" },
        { d: "M15.5 9a4 4 0 0 1 0 6" }
    ]
    readonly property var icSpeakerMute: [
        { d: "M4 9.5h3l4.5-4v13l-4.5-4H4z" },
        { d: "M16 9.5l5 5M21 9.5l-5 5" }
    ]
    readonly property var icMic: [
        { d: "M9 3h6v11a3 3 0 0 1-6 0z" },
        { d: "M5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v3" }
    ]
    readonly property var icLock: [
        { d: "M5.5 10.5h13v10h-13z" },
        { d: "M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5" }
    ]
    readonly property var icPlay: [{ d: "M8 5.5v13l10-6.5z", fill: true }]
    readonly property var icPause: [{ d: "M8 5.5h3v13H8zM13 5.5h3v13h-3z", fill: true }]
    readonly property var icNext: [{ d: "M6 6l9 6-9 6zM16 6h2v12h-2z", fill: true }]
    readonly property var icSliders: [
        { d: "M4 7h8.5M17 7h3M4 17h2.5M11 17h9" },
        { d: "M12.6 7a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0" },
        { d: "M6.6 17a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0" }
    ]

    // ---- command runner ----------------------------------------------------
    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => disconnectSource(sourceName)
    }
    function run(cmd) {
        exec.connectSource(cmd);
    }

    // ---- Wi-Fi -------------------------------------------------------------
    PlasmaNM.EnabledConnections { id: enabledConns }
    PlasmaNM.AvailableDevices { id: availDevs }
    PlasmaNM.Handler { id: nmHandler }
    property string activeSsid: ""
    Repeater {
        model: PlasmaNM.NetworkModel {}
        delegate: Item {
            visible: false
            readonly property bool activeWifi: model.ConnectionState === PlasmaNM.Enums.Activated && model.Type === PlasmaNM.Enums.Wireless
            Component.onCompleted: if (activeWifi) root.activeSsid = model.Ssid
        }
    }

    // ---- Focus / notification inhibition ----------------------------------
    NotificationManager.Settings { id: notificationSettings }
    function checkInhibition() {
        if (!NotificationManager.Server.valid) {
            return true;
        }
        const until = notificationSettings.notificationsInhibitedUntil;
        if (until && until > new Date()) {
            return true;
        }
        if (notificationSettings.notificationsInhibitedByApplication) {
            return true;
        }
        if (notificationSettings.inhibitNotificationsWhenScreensMirrored && notificationSettings.screensMirrored) {
            return true;
        }
        return false;
    }
    function toggleDnd() {
        if (checkInhibition()) {
            notificationSettings.notificationsInhibitedUntil = undefined;
            notificationSettings.revokeApplicationInhibitions();
            notificationSettings.screensMirrored = false;
            notificationSettings.save();
            return;
        }
        const d = new Date();
        d.setFullYear(d.getFullYear() + 1);
        notificationSettings.notificationsInhibitedUntil = d;
        notificationSettings.save();
    }

    // ---- Brightness / night light / keyboard backlight ---------------------
    ScreenBrightnessControl {
        id: screenBrightness
        isSilent: false
    }
    KeyboardBrightnessControl { id: kbdBrightness }

    // ---- Sound / mic -------------------------------------------------------
    readonly property var sink: Vol.PreferredDevice.sink
    readonly property var source: Vol.PreferredDevice.source
    readonly property bool hasSink: sink !== null && sink !== undefined && sink.name !== "auto_null"
    readonly property real sinkFraction: hasSink ? Math.min(1, sink.volume / Vol.PulseAudio.NormalVolume) : 0

    // ---- Media -------------------------------------------------------------
    Mpris.Mpris2Model { id: mprisModel }
    readonly property var player: mprisModel.currentPlayer
    readonly property bool playing: player !== null && player !== undefined && player.playbackStatus === Mpris.PlaybackStatus.Playing


    // ---- Shared geometry ---------------------------------------------------
    readonly property int cardWidth: 340
    readonly property int innerWidth: 312
    readonly property int cardPadding: 14
    readonly property int rowSpacing: 10

    // ---- Compact representation -------------------------------------------
    toolTipMainText: i18n("Control Center")
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    hideOnWindowDeactivate: true

    compactRepresentation: MouseArea {
        id: compactArea
        implicitWidth: Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing * 2
        implicitHeight: implicitWidth
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded

        Glyph {
            anchors.centerIn: parent
            size: Kirigami.Units.iconSizes.small
            paths: root.icSliders
            color: Kirigami.Theme.textColor
        }
    }

    // ---- Full representation ----------------------------------------------
    // The popup dialog itself is the panel (theme dialog background, radius 14). Its size
    // is pinned to the content: Plasma otherwise opens popups at a default/remembered size
    // and the extra area showed as a second white panel around the card.
    fullRepresentation: Item {
        readonly property real contentWidth: root.cardWidth
        readonly property real contentHeight: column.height + root.cardPadding * 2
        implicitWidth: contentWidth
        implicitHeight: contentHeight
        Layout.minimumWidth: contentWidth
        Layout.maximumWidth: contentWidth
        Layout.preferredWidth: contentWidth
        Layout.minimumHeight: contentHeight
        Layout.maximumHeight: contentHeight
        Layout.preferredHeight: contentHeight

        Item {
            id: card
            width: root.cardWidth
            height: column.height + root.cardPadding * 2

            Column {
                id: column
                x: root.cardPadding
                y: root.cardPadding
                width: root.innerWidth
                spacing: root.rowSpacing

                Row {
                    spacing: root.rowSpacing
                    BigTile {
                        width: (root.innerWidth - root.rowSpacing) / 2
                        title: i18n("Wi-Fi")
                        subtitle: !enabledConns.wirelessEnabled ? i18n("Off")
                                 : (root.activeSsid !== "" ? root.activeSsid : i18n("Not Connected"))
                        glyph: root.icWifi
                        active: enabledConns.wirelessEnabled
                        enabled: availDevs.wirelessDeviceAvailable
                        onActivated: nmHandler.enableWireless(!enabledConns.wirelessEnabled)
                        onSecondary: root.run("systemsettings kcm_networkmanagement")
                    }
                    BigTile {
                        width: (root.innerWidth - root.rowSpacing) / 2
                        title: i18n("Focus")
                        subtitle: root.checkInhibition() ? i18n("On") : i18n("Off")
                        glyph: root.icMoon
                        active: root.checkInhibition()
                        onActivated: root.toggleDnd()
                    }
                }

                Row {
                    spacing: root.rowSpacing
                    SmallTile {
                        width: (root.innerWidth - 3 * root.rowSpacing) / 4
                        label: i18n("Mirror")
                        glyph: root.icDisplay
                        onActivated: root.run("systemsettings kcm_kscreen")
                    }
                    SmallTile {
                        width: (root.innerWidth - 3 * root.rowSpacing) / 4
                        label: i18n("Backlight")
                        glyph: root.icSun
                        active: kbdBrightness.brightness > 0
                        enabled: kbdBrightness.isBrightnessAvailable
                        onActivated: kbdBrightness.brightness = kbdBrightness.brightness > 0 ? 0 : kbdBrightness.brightnessMax
                    }
                    SmallTile {
                        width: (root.innerWidth - 3 * root.rowSpacing) / 4
                        label: i18n("Mic")
                        glyph: root.icMic
                        active: root.source !== null && root.source !== undefined && !root.source.muted
                        enabled: root.source !== null && root.source !== undefined
                        onActivated: root.source.muted = !root.source.muted
                    }
                    SmallTile {
                        width: (root.innerWidth - 3 * root.rowSpacing) / 4
                        label: i18n("Lock")
                        glyph: root.icLock
                        onActivated: root.run("loginctl lock-session")
                    }
                }

                SliderCard {
                    width: root.innerWidth
                    visible: screenBrightness.isBrightnessAvailable
                    title: i18n("Display")
                    glyph: root.icSun
                    value: screenBrightness.brightnessMax > 0 ? screenBrightness.brightness / screenBrightness.brightnessMax : 0
                    onMoved: (v) => screenBrightness.brightness = Math.max(1, Math.round(v * screenBrightness.brightnessMax))
                }

                SliderCard {
                    width: root.innerWidth
                    visible: root.hasSink
                    title: i18n("Sound")
                    glyph: root.sinkFraction === 0 || root.sink.muted ? root.icSpeakerMute
                         : (root.sinkFraction < 0.5 ? root.icSpeakerLow : root.icSpeaker)
                    value: root.sinkFraction
                    onMoved: (v) => root.sink.volume = Math.round(v * Vol.PulseAudio.NormalVolume)
                }

                Rectangle {
                    id: mediaCard
                    width: root.innerWidth
                    height: 62
                    radius: 16
                    color: root.tileFill
                    border.width: 1
                    border.color: root.tileStroke
                    visible: root.player !== null && root.player !== undefined

                    Rectangle {
                        id: art
                        x: 10
                        y: 10
                        width: 42
                        height: 42
                        radius: 10
                        color: root.trackColor
                        clip: true
                        Image {
                            anchors.fill: parent
                            source: root.player ? root.player.artUrl : ""
                            fillMode: Image.PreserveAspectCrop
                        }
                    }
                    Text {
                        x: 62
                        y: 11
                        width: mediaCard.width - 62 - 100
                        text: root.player ? root.player.track : ""
                        color: root.textPrimary
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 62
                        y: 30
                        width: mediaCard.width - 62 - 100
                        text: root.player ? root.player.artist : ""
                        color: root.textSecondary
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        MediaButton {
                            glyph: root.playing ? root.icPause : root.icPlay
                            onClicked: root.player.PlayPause()
                        }
                        MediaButton {
                            glyph: root.icNext
                            onClicked: root.player.Next()
                        }
                    }
                }
            }
        }
    }

    // ---- inline components -------------------------------------------------

    component Glyph: Item {
        id: glyph
        property var paths: []
        property color color: root.textPrimary
        property real size: 24
        implicitWidth: size
        implicitHeight: size

        Repeater {
            model: glyph.paths
            Shape {
                required property var modelData
                width: 24
                height: 24
                scale: glyph.size / 24
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: modelData.fill ? "transparent" : glyph.color
                    fillColor: modelData.fill ? glyph.color : "transparent"
                    strokeWidth: modelData.fill ? 0 : 1.75
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: modelData.d }
                }
            }
        }
    }

    component BigTile: Rectangle {
        id: big
        property string title
        property string subtitle
        property var glyph: []
        property bool active: false
        signal activated()
        signal secondary()

        height: 62
        radius: 16
        color: root.tileFill
        border.width: 1
        border.color: root.tileStroke
        opacity: big.enabled ? 1 : 0.4

        Rectangle {
            id: badge
            width: 34
            height: 34
            radius: 17
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient {
                GradientStop { position: 0; color: big.active ? root.accentTop : root.iconOff }
                GradientStop { position: 1; color: big.active ? root.accentBottom : root.iconOff }
            }
            Glyph {
                anchors.centerIn: parent
                size: 18
                paths: big.glyph
                color: "white"
            }
        }
        Column {
            anchors.left: badge.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            Text {
                width: parent.width
                text: big.title
                color: root.textPrimary
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: big.subtitle
                color: root.textSecondary
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }
        MouseArea {
            anchors.fill: parent
            enabled: big.enabled
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: (mouse) => mouse.button === Qt.RightButton ? big.secondary() : big.activated()
        }
    }

    component SmallTile: Rectangle {
        id: small
        property string label
        property var glyph: []
        property bool active: false
        signal activated()

        height: 74
        radius: 16
        color: root.tileFill
        border.width: 1
        border.color: root.tileStroke
        opacity: small.enabled ? 1 : 0.4

        Rectangle {
            id: sbadge
            width: 32
            height: 32
            radius: 16
            anchors.horizontalCenter: parent.horizontalCenter
            y: 10
            gradient: Gradient {
                GradientStop { position: 0; color: small.active ? root.accentTop : root.iconOff }
                GradientStop { position: 1; color: small.active ? root.accentBottom : root.iconOff }
            }
            Glyph {
                anchors.centerIn: parent
                size: 17
                paths: small.glyph
                color: "white"
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 50
            text: small.label
            color: root.textPrimary
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea {
            anchors.fill: parent
            enabled: small.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: small.activated()
        }
    }

    component SliderCard: Rectangle {
        id: slider
        property string title
        property var glyph: []
        property real value: 0
        signal moved(real v)

        height: 62
        radius: 16
        color: root.tileFill
        border.width: 1
        border.color: root.tileStroke

        Text {
            x: 14
            y: 9
            text: slider.title
            color: root.textPrimary
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        Rectangle {
            id: track
            x: 14
            y: 30
            width: slider.width - 28
            height: 22
            radius: 11
            color: root.trackColor
            clip: true

            Rectangle {
                width: Math.max(track.height, track.width * Math.min(1, Math.max(0, slider.value)))
                height: track.height
                radius: 11
                color: root.sliderFill
                border.width: 1
                border.color: root.sliderEdge
            }
            Glyph {
                x: 7
                anchors.verticalCenter: parent.verticalCenter
                size: 14
                paths: slider.glyph
                color: root.textSecondary
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: (mouse) => slider.moved(Math.min(1, Math.max(0, mouse.x / track.width)))
                onPositionChanged: (mouse) => {
                    if (pressed) {
                        slider.moved(Math.min(1, Math.max(0, mouse.x / track.width)));
                    }
                }
            }
        }
    }

    component MediaButton: Item {
        id: mb
        property var glyph: []
        signal clicked()
        width: 28
        height: 28
        Glyph {
            anchors.centerIn: parent
            size: 16
            paths: mb.glyph
            color: root.textPrimary
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: mb.clicked()
        }
    }
}
