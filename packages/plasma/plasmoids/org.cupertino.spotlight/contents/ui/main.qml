import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Plasmoid.icon: "search"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: i18n("Spotlight")
    toolTipSubText: i18n("Search apps, files and more")

    // Light is the kit (system/launcher.svg); dark is derived from the Cupertino token spec.
    readonly property bool dark: Kirigami.Theme.backgroundColor.hsvValue < 0.5
    readonly property color textColor: dark ? "#ECEDEF" : "#1F2328"
    readonly property color secondaryColor: dark ? "#A1A6AF" : "#6B7280"
    readonly property color tertiaryColor: dark ? "#6B7280" : "#A1A6AF"
    readonly property color cardColor: dark ? "#26282C" : "#FFFFFF"
    readonly property color accent: "#2F6FEB"

    compactRepresentation: MouseArea {
        id: compactArea
        hoverEnabled: true
        Layout.minimumWidth: Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing * 2
        Layout.minimumHeight: Layout.minimumWidth
        onClicked: root.toggleSpotlight()

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.small
            height: width
            source: "search"
            active: compactArea.containsMouse
        }
    }

    // The kit Spotlight is a centred floating card, not a panel popup: the applet itself
    // never expands; clicks and the global shortcut toggle a frameless Dialog instead.
    fullRepresentation: Item {}
    activationTogglesExpanded: false
    onExpandedChanged: () => { if (root.expanded) root.expanded = false; }
    Connections {
        target: Plasmoid
        function onActivated() { root.toggleSpotlight(); }
    }

    function toggleSpotlight() {
        if (dlg.visible) {
            dlg.visible = false;
            return;
        }
        dlg.place();
        dlg.visible = true;
        dlg.requestActivate();
    }

    PlasmaCore.Dialog {
        id: dlg
        visible: false
        location: PlasmaCore.Types.Floating
        flags: Qt.WindowStaysOnTopHint
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: true

        // Horizontally centred, card top at ~18% of the screen like the kit desktop.
        function place() {
            const g = Plasmoid.containment.screenGeometry;
            x = g.x + Math.round((g.width - panel.implicitWidth) / 2);
            y = g.y + Math.round(g.height * 0.14);
        }

        onVisibleChanged: if (visible) panel.reset()

    // Panel: 740x422, every child positioned in panel coordinates taken from the kit SVG.
    mainItem: Item {
        id: panel
        implicitWidth: 740
        implicitHeight: 422
        width: implicitWidth
        height: implicitHeight
        Kicker.RunnerModel {
            id: runnerModel
            appletInterface: root
            mergeResults: true
            query: searchField.text
        }

        // With mergeResults the runner model is one group; its single sub-model holds the flat match list.
        readonly property var matches: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null
        readonly property int matchCount: matches ? matches.count : 0

        readonly property string topTitle: matchCount > 0 ? String(matches.data(matches.index(0, 0), Qt.DisplayRole) ?? "") : ""

        // Inline completion: the top hit's remainder, shown only while the query is a prefix of it.
        readonly property string ghost: {
            const q = searchField.text;
            if (q === "" || topTitle.length <= q.length || !topTitle.toLowerCase().startsWith(q.toLowerCase()))
                return "";
            return topTitle.slice(q.length);
        }

        function activate() {
            if (list.currentIndex < 0 || matchCount === 0)
                return;
            matches.trigger(list.currentIndex, "", null);
            dlg.visible = false;
        }

        function reset() {
            searchField.clear();
            list.currentIndex = 0;
            searchField.forceActiveFocus();
        }

        // Card: kit rect (50,30) 640x322, radius 20, drop shadow dy20 blur22 @ 0.28.
        Rectangle {
            x: 50
            y: 30
            width: 640
            height: 322
            radius: 20
            color: root.cardColor
            opacity: 1   // no blur behind a Dialog here, so translucency would show content through
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.28
                shadowVerticalOffset: 20
                shadowBlur: 0.6
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: "transparent"
                border.width: 1
                border.color: root.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.12)
            }
        }

        // Search glyph at (70,47), 24px.
        Image {
            x: 70
            y: 47
            width: 24
            height: 24
            source: Qt.resolvedUrl("../icons/search.svg")
            sourceSize.width: 24
            sourceSize.height: 24
        }

        // Input at x 108; caret, ghost, and text share the same line (kit baseline ~ y 67).
        TextInput {
            id: searchField
            x: 108
            y: 47
            width: 500
            height: 26
            verticalAlignment: TextInput.AlignVCenter
            font.pixelSize: 22
            color: root.textColor
            selectionColor: root.accent
            selectedTextColor: "#FFFFFF"
            clip: true

            cursorDelegate: Rectangle {
                width: 2
                radius: 1
                color: root.accent
            }

            onTextChanged: list.currentIndex = 0

            function complete() {
                if (panel.ghost !== "")
                    text = panel.topTitle;
            }

            Keys.onEscapePressed: dlg.visible = false
            Keys.onReturnPressed: panel.activate()
            Keys.onEnterPressed: panel.activate()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onTabPressed: complete()
            Keys.onRightPressed: event => {
                if (cursorPosition === text.length) {
                    complete();
                    event.accepted = true;
                } else {
                    event.accepted = false;
                }
            }
        }

        // Ghost completion sits directly after the typed text, in the kit's tertiary grey.
        Text {
            x: searchField.x + searchField.contentWidth
            y: searchField.y
            height: searchField.height
            verticalAlignment: Text.AlignVCenter
            text: panel.ghost
            font.pixelSize: 22
            color: root.tertiaryColor
        }

        // Divider at y 87.5, full card width, 8% ink.
        Rectangle {
            x: 50
            y: 87
            width: 640
            height: 1
            color: root.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
        }

        Text {
            visible: panel.matchCount > 0
            x: 70
            y: 98
            text: i18n("Top hit")
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.tertiaryColor
        }

        // Top hit at y 116 (48 tall); result groups below it with 40px rows.
        ListView {
            id: list
            x: 58
            y: 116
            width: 624
            height: 224
            clip: true
            model: panel.matches
            currentIndex: 0
            // A model reset clears currentIndex to -1; keep the top hit selected whenever results change.
            onCountChanged: currentIndex = count > 0 ? 0 : -1
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds

            // Group headers. The first section holds the top hit, whose header is suppressed.
            section.property: "group"
            section.criteria: ViewSection.FullString
            section.delegate: Item {
                id: groupHeader
                required property string section
                readonly property bool isFirst: y === 0
                width: list.width
                height: isFirst ? 0 : 22

                Text {
                    visible: !groupHeader.isFirst
                    x: 12
                    y: 4
                    text: groupHeader.section
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    color: root.tertiaryColor
                }
            }

            delegate: Item {
                id: row
                readonly property bool isTop: index === 0
                readonly property bool sel: index === list.currentIndex

                width: list.width
                height: isTop ? 48 : 40

                // Selected row takes the kit's accent gradient (radius 10).
                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    visible: row.sel
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#4D8AF7"
                        }
                        GradientStop {
                            position: 1
                            color: root.accent
                        }
                    }
                }

                // Top hit: 32px icon, 14px semibold title over 12px subtitle.
                Kirigami.Icon {
                    visible: row.isTop
                    x: 7.5
                    y: 3.5
                    width: 32
                    height: 32
                    source: model.decoration
                }

                Text {
                    visible: row.isTop
                    x: 56
                    y: 9
                    width: 440
                    text: model.display ?? ""
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: row.sel ? "#FFFFFF" : root.textColor
                    elide: Text.ElideRight
                }

                Text {
                    visible: row.isTop && (model.description ?? "") !== ""
                    x: 56
                    y: 24
                    width: 440
                    text: model.description ?? ""
                    font.pixelSize: 12
                    color: row.sel ? "#FFFFFF" : root.secondaryColor
                    opacity: row.sel ? 0.85 : 1
                    elide: Text.ElideRight
                }

                // "return" hint on the selected top hit: 58x22, radius 6, white at 22%.
                Rectangle {
                    visible: row.isTop && row.sel
                    x: parent.width - 16 - width
                    y: 13
                    width: 58
                    height: 22
                    radius: 6
                    color: Qt.rgba(1, 1, 1, 0.22)

                    Text {
                        anchors.centerIn: parent
                        text: i18n("return")
                        font.pointSize: 8.625
                        font.weight: Font.Medium
                        color: "#FFFFFF"
                    }
                }

                // Result rows: 28px icon at row top +6, 14px title baseline +29, subtext right-aligned to x 666.
                Kirigami.Icon {
                    visible: !row.isTop
                    x: 10
                    y: 6
                    width: 28
                    height: 28
                    source: model.decoration
                }

                Text {
                    visible: !row.isTop
                    x: 56
                    y: 15
                    width: 440
                    text: model.display ?? ""
                    font.pixelSize: 14
                    color: row.sel ? "#FFFFFF" : root.textColor
                    elide: Text.ElideRight
                }

                Text {
                    visible: !row.isTop && (model.description ?? "") !== ""
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    y: 14
                    text: model.description ?? ""
                    font.pixelSize: 12
                    color: row.sel ? "#FFFFFF" : root.tertiaryColor
                    opacity: row.sel ? 0.85 : 1
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        list.currentIndex = index;
                        panel.activate();
                    }
                }
            }
        }
    }
    }
}
