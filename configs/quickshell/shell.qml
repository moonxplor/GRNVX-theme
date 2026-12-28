import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

ShellRoot {
    id: shellRoot

    function toggleLauncher() {
        launcherOverlay.isOpen = !launcherOverlay.isOpen;
        if (launcherOverlay.isOpen) {
            powerMenu.visible = false;
            launcherOverlay.resetAndFocus();
        }
    }

    IpcHandler {
        target: "launcher"
        function toggle() {
            shellRoot.toggleLauncher();
        }
    }

    PanelWindow {
        id: root

        // System status properties
        property int volume: 100
        property bool isMuted: false
        property int brightness: 100
        property int batteryCapacity: 100
        property string batteryStatus: "Discharging"
        property string wifiSsid: "Offline"

        // Process to poll system status (volume, brightness, battery, wifi)
        Process {
            id: statusProc
            command: ["/home/moonxplor/.local/bin/hypr-status.sh"]
            running: true
            stdout: SplitParser {
                onRead: data => {
                    var p = data.trim().split("|");
                    if (p.length >= 6) {
                        root.volume = parseInt(p[0]) || 0;
                        root.isMuted = p[1] === "true";
                        root.brightness = parseInt(p[2]) || 0;
                        root.batteryCapacity = parseInt(p[3]) || 0;
                        root.batteryStatus = p[4];
                        root.wifiSsid = p[5];
                    }
                }
            }
        }

        Timer {
            id: statusTimer
            interval: 2500
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                if (!statusProc.running) statusProc.running = true;
            }
        }

        // Process to run system actions reliably without shell path issues
        Process {
            id: actionProc
            command: ["sh", "-c", "echo"]
            function exec(cmd) {
                command = ["sh", "-c", cmd];
                running = true;
            }
        }

        // Function to dynamically get open application logos for each workspace
        function getAppLogos(wsId) {
            try {
                if (!Hyprland.clients || !Hyprland.clients.values) return "";
                var icons = [];
                var seen = {};
                for (var i = 0; i < Hyprland.clients.values.length; i++) {
                    var client = Hyprland.clients.values[i];
                    if (client && client.workspace && client.workspace.id === wsId) {
                        var cls = (client.class || "").toLowerCase();
                        var icon = "";
                        if (cls.indexOf("kitty") !== -1) icon = "󰄛";
                        else if (cls.indexOf("discord") !== -1) icon = "󰙯";
                        else if (cls.indexOf("brave") !== -1 || cls.indexOf("firefox") !== -1 || cls.indexOf("browser") !== -1) icon = "󰈹";
                        else if (cls.indexOf("thunar") !== -1) icon = "󰉋";
                        else if (cls.indexOf("code") !== -1) icon = "󰆍";
                        else if (cls.indexOf("telegram") !== -1 || cls.indexOf("whatsapp") !== -1) icon = "󰖣";
                        else if (cls.indexOf("spotify") !== -1) icon = "󰓇";
                        else icon = "󰖲";

                        if (icon && !seen[icon]) {
                            seen[icon] = true;
                            icons.push(icon);
                        }
                    }
                }
                return icons.length > 0 ? " " + icons.join(" ") : "";
            } catch (e) {
                return "";
            }
        }

        // Top bar positioning
        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: 38
        exclusiveZone: 38
        color: "transparent"

        // Floating Glass Pill Container
        Rectangle {
            id: barPill
            anchors.fill: parent
            anchors.topMargin: 4
            anchors.bottomMargin: 2
            anchors.leftMargin: 8
            anchors.rightMargin: 8

            color: "#c0232a2e" // Everforest dark translucent
            radius: 12
            border.color: "#60a7c080" // Soft green accent border
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                // =============================================================
                // Left: Garuda Eagle Launcher + Workspaces (1 - 7)
                // =============================================================
                RowLayout {
                    spacing: 5

                    // Official Garuda Eagle Launcher Icon
                    Rectangle {
                        width: 28
                        height: 24
                        radius: 6
                        color: launcherOverlay.isOpen ? "#35a7c080" : (launcherBtnMouse.containsMouse ? "#304448" : "#253438")
                        border.color: launcherOverlay.isOpen ? "#a7c080" : (launcherBtnMouse.containsMouse ? "#80a7c080" : "#40a7c080")
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                        Image {
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            source: "/home/moonxplor/Downloads/garuda-theme/icons/garuda-eagle.png"
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        MouseArea {
                            id: launcherBtnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: shellRoot.toggleLauncher()
                        }
                    }

                // Workspace Pills Repeater: Dynamically shows open & active workspaces
                Repeater {
                    model: Hyprland.workspaces

                    Rectangle {
                        id: wsBtn
                        required property var modelData

                        visible: modelData && modelData.id > 0
                        property bool isFocused: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === modelData.id
                        property string appLogos: modelData ? root.getAppLogos(modelData.id) : ""
                        
                        implicitWidth: visible ? wsText.implicitWidth + 14 : 0
                        implicitHeight: visible ? 24 : 0
                        height: 24
                        radius: 6
                        color: isFocused ? "#35a7c080" : (wsMouse.containsMouse ? "#203036" : "transparent")
                        border.color: isFocused ? "#a7c080" : (wsMouse.containsMouse ? "#60a7c080" : "#30505a")
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        Behavior on implicitWidth { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                        Text {
                            id: wsText
                            anchors.centerIn: parent
                            text: (modelData && modelData.name !== "" ? modelData.name : (modelData ? modelData.id : "")) + wsBtn.appLogos
                            font.family: "JetBrainsMono Nerd Font"
                            font.bold: isFocused
                            font.pixelSize: 12
                            color: isFocused ? "#a7c080" : "#9da9a0"
                            Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        }

                        MouseArea {
                            id: wsMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData && typeof modelData.activate === "function") {
                                    modelData.activate();
                                } else if (modelData) {
                                    Hyprland.dispatch("workspace " + modelData.id);
                                }
                            }
                        }
                    }
                }
            }

            // Expanding Spacer
            Item {
                Layout.fillWidth: true
            }

            // =============================================================
            // Center: Digital Clock & Date Pill
            // =============================================================
            Rectangle {
                implicitWidth: clockText.implicitWidth + 20
                height: 25
                radius: 7
                color: "#253438"
                border.color: "#40a7c080"
                border.width: 1

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: {
                        var now = new Date();
                        clockText.text = "󱎫 " + Qt.formatDateTime(now, "h:mm AP") + "   󰃭 " + Qt.formatDateTime(now, "MMM d");
                    }
                }

                Text {
                    id: clockText
                    anchors.centerIn: parent
                    text: {
                        var now = new Date();
                        return "󱎫 " + Qt.formatDateTime(now, "h:mm AP") + "   󰃭 " + Qt.formatDateTime(now, "MMM d");
                    }
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#d3c6aa"
                }
            }

            // Expanding Spacer
            Item {
                Layout.fillWidth: true
            }

            // =============================================================
            // Right: System Tray & Status Icons (Like Plasma 6)
            // =============================================================
            RowLayout {
                spacing: 5

                // 1. Network / WiFi Status Pill
                Rectangle {
                    implicitWidth: wifiRow.implicitWidth + 12
                    height: 24
                    radius: 6
                    color: wifiMouse.containsMouse ? "#304448" : "#253438"
                    border.color: wifiMouse.containsMouse ? "#7ea863" : "#30a7c080"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    RowLayout {
                        id: wifiRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: root.wifiSsid === "Offline" ? "󰤭" : "󰤨"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            color: root.wifiSsid === "Offline" ? "#e67e80" : "#a7c080"
                        }

                        Text {
                            text: root.wifiSsid
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            color: "#d3c6aa"
                            elide: Text.ElideRight
                            Layout.maximumWidth: 90
                        }
                    }

                    MouseArea {
                        id: wifiMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            actionProc.exec("/home/moonxplor/.local/bin/hypr-network.sh");
                            Hyprland.dispatch("exec /home/moonxplor/.local/bin/hypr-network.sh");
                        }
                    }
                }

                // 2. Bluetooth Pill
                Rectangle {
                    width: 26
                    height: 24
                    radius: 6
                    color: btMouse.containsMouse ? "#304448" : "#253438"
                    border.color: btMouse.containsMouse ? "#7ea863" : "#30a7c080"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰂯"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        color: "#7fbbb3"
                    }

                    MouseArea {
                        id: btMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            actionProc.exec("/home/moonxplor/.local/bin/hypr-bluetooth.sh");
                            Hyprland.dispatch("exec /home/moonxplor/.local/bin/hypr-bluetooth.sh");
                        }
                    }
                }

                // 3. Audio / Volume Pill
                Rectangle {
                    implicitWidth: volRow.implicitWidth + 12
                    height: 24
                    radius: 6
                    color: volMouse.containsMouse ? "#304448" : "#253438"
                    border.color: volMouse.containsMouse ? "#7ea863" : "#30a7c080"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    RowLayout {
                        id: volRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: root.isMuted ? "󰝟" : (root.volume > 60 ? "󰕾" : (root.volume > 20 ? "󰖀" : "󰕿"))
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            color: root.isMuted ? "#e67e80" : "#a7c080"
                        }

                        Text {
                            text: root.isMuted ? "Muted" : root.volume + "%"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            color: "#d3c6aa"
                        }
                    }

                    MouseArea {
                        id: volMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                Hyprland.dispatch("exec command -v pavucontrol >/dev/null && pavucontrol || plasma-open-settings kcm_pulseaudio");
                            } else {
                                Hyprland.dispatch("exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle");
                                statusTimer.restart();
                            }
                        }
                        onWheel: wheel => {
                            if (wheel.angleDelta.y > 0) {
                                Hyprland.dispatch("exec wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+");
                            } else {
                                Hyprland.dispatch("exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-");
                            }
                            statusTimer.restart();
                        }
                    }
                }

                // 4. Brightness Pill
                Rectangle {
                    implicitWidth: brightRow.implicitWidth + 12
                    height: 24
                    radius: 6
                    color: brightMouse.containsMouse ? "#304448" : "#253438"
                    border.color: brightMouse.containsMouse ? "#7ea863" : "#30a7c080"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    RowLayout {
                        id: brightRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: "󰃠"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            color: "#dbbc7f"
                        }

                        Text {
                            text: root.brightness + "%"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            color: "#d3c6aa"
                        }
                    }

                    MouseArea {
                        id: brightMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Hyprland.dispatch("exec brightnessctl set +10%");
                            statusTimer.restart();
                        }
                        onWheel: wheel => {
                            if (wheel.angleDelta.y > 0) {
                                Hyprland.dispatch("exec brightnessctl set +5%");
                            } else {
                                Hyprland.dispatch("exec brightnessctl set 5%-");
                            }
                            statusTimer.restart();
                        }
                    }
                }

                // 5. Battery Status Pill
                Rectangle {
                    implicitWidth: batRow.implicitWidth + 12
                    height: 24
                    radius: 6
                    color: "#253438"
                    border.color: "#30a7c080"
                    border.width: 1

                    RowLayout {
                        id: batRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: root.batteryStatus === "Charging" ? "󰂄" : (root.batteryCapacity > 85 ? "󰁹" : (root.batteryCapacity > 60 ? "󰂁" : (root.batteryCapacity > 40 ? "󰁿" : (root.batteryCapacity > 20 ? "󰁽" : "󰁻"))))
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            color: root.batteryCapacity <= 20 && root.batteryStatus !== "Charging" ? "#e67e80" : "#83c092"
                        }

                        Text {
                            text: root.batteryCapacity + "%"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            color: "#d3c6aa"
                        }
                    }
                }

                // Separator
                Rectangle {
                    width: 1
                    height: 16
                    color: "#35505a"
                }

                // 6. Terminal Quick Launcher
                Rectangle {
                    width: 26
                    height: 24
                    radius: 6
                    color: kittyMouse.containsMouse ? "#304448" : "#253438"
                    border.color: kittyMouse.containsMouse ? "#7ea863" : "#30a7c080"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰄛" // Kitty icon
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        color: "#a7c080"
                    }

                    MouseArea {
                        id: kittyMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            actionProc.exec("/home/moonxplor/.local/bin/kitty");
                            Hyprland.dispatch("exec /home/moonxplor/.local/bin/kitty");
                        }
                    }
                }

                // 7. Clipboard Quick Launcher
                Rectangle {
                    width: 26
                    height: 24
                    radius: 6
                    color: clipMouse.containsMouse ? "#304448" : "#253438"
                    border.color: clipMouse.containsMouse ? "#7ea863" : "#30a7c080"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰅍"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        color: "#7fbbb3"
                    }

                    MouseArea {
                        id: clipMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            actionProc.exec("/home/moonxplor/.local/bin/hypr-clipboard.sh");
                            Hyprland.dispatch("exec /home/moonxplor/.local/bin/hypr-clipboard.sh");
                        }
                    }
                }

                // 8. Power / Leave Pill
                Rectangle {
                    width: 26
                    height: 24
                    radius: 6
                    color: powerBtnMouse.containsMouse || powerMenu.visible ? "#3a2d33" : "#253438"
                    border.color: powerMenu.visible || powerBtnMouse.containsMouse ? "#e67e80" : "#40e67e80"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: "⏻"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        color: "#e67e80"
                    }

                    MouseArea {
                        id: powerBtnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                actionProc.exec("/home/moonxplor/.local/bin/hypr-power.sh");
                                Hyprland.dispatch("exec /home/moonxplor/.local/bin/hypr-power.sh");
                            } else {
                                powerMenu.visible = !powerMenu.visible;
                            }
                        }
                    }
                }

            }
        }
    }

    // Native Everforest Power Menu Popup
    PopupWindow {
        id: powerMenu
        anchor.window: root
        anchor.rect.x: root.width - implicitWidth - 10
        anchor.rect.y: 36
        implicitWidth: 160
        implicitHeight: powerCol.implicitHeight + 16
        visible: false
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: "#091b10"
            border.color: "#8ca7c080"
            border.width: 1

            Image {
                id: powerBgImage
                anchors.fill: parent
                anchors.margins: 1
                source: Qt.resolvedUrl("logout-bg.jpg")
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                visible: false
            }

            Rectangle {
                id: powerBgMask
                anchors.fill: powerBgImage
                radius: 7
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                anchors.fill: powerBgImage
                source: powerBgImage
                maskEnabled: true
                maskSource: powerBgMask
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 7
                color: "#a807180d"
            }

            ColumnLayout {
                id: powerCol
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Repeater {
                    model: [
                        { name: "Lock Screen", icon: "󰌾", color: "#7fbbb3", cmd: "hyprlock || swaylock || loginctl lock-session" },
                        { name: "Log Out",     icon: "󰍃", color: "#dbbc7f", cmd: "hyprctl dispatch exit || loginctl terminate-user $USER" },
                        { name: "Suspend",     icon: "󰤄", color: "#83c092", cmd: "systemctl suspend" },
                        { name: "Reboot",      icon: "󰜉", color: "#e69875", cmd: "systemctl reboot" },
                        { name: "Shut Down",   icon: "⏻", color: "#e67e80", cmd: "systemctl poweroff" }
                    ]

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        radius: 4
                        color: optMouse.containsMouse ? "#991b5231" : "transparent"
                        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: modelData.icon
                                font.family: "JetBrainsMono Nerd Font"
                                color: modelData.color
                                font.pixelSize: 13
                            }
                            Text {
                                text: modelData.name
                                font.family: "JetBrainsMono Nerd Font"
                                color: "#e6efe2"
                                font.pixelSize: 12
                            }
                        }

                        MouseArea {
                            id: optMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                powerMenu.visible = false;
                                actionProc.exec(modelData.cmd);
                                Hyprland.dispatch("exec " + modelData.cmd);
                            }
                        }
                    }
                }
            }
        }
    }
    }

    // =========================================================================
    // Squared Application Launcher Popup with Search Bar (460x460)
    // =========================================================================
    PanelWindow {
        id: launcherOverlay
        property bool isOpen: false
        visible: isOpen || backdrop.opacity > 0.01
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        color: "transparent"

        property string searchQuery: ""
        property int selectedIndex: 0

        readonly property var allApps: {
            var raw = DesktopEntries.applications.values || [];
            var list = [];
            for (var i = 0; i < raw.length; i++) {
                var entry = raw[i];
                if (entry && !entry.noDisplay && entry.name && entry.name.length > 0) {
                    list.push(entry);
                }
            }
            list.sort(function(a, b) {
                return a.name.toLowerCase().localeCompare(b.name.toLowerCase());
            });
            return list;
        }

        readonly property var filteredApps: {
            var q = launcherOverlay.searchQuery.trim().toLowerCase();
            var apps = launcherOverlay.allApps;
            if (q.length === 0) return apps;

            var prefixMatches = [];
            var nameMatches = [];
            var otherMatches = [];

            for (var i = 0; i < apps.length; i++) {
                var a = apps[i];
                var name = (a.name || "").toLowerCase();
                var gen = (a.genericName || "").toLowerCase();
                var comment = (a.comment || "").toLowerCase();
                var cats = a.categories ? a.categories.join(" ").toLowerCase() : "";
                var keys = a.keywords ? a.keywords.join(" ").toLowerCase() : "";

                if (name.indexOf(q) === 0) {
                    prefixMatches.push(a);
                } else if (name.indexOf(q) !== -1) {
                    nameMatches.push(a);
                } else if (gen.indexOf(q) !== -1 || comment.indexOf(q) !== -1 || cats.indexOf(q) !== -1 || keys.indexOf(q) !== -1) {
                    otherMatches.push(a);
                }
            }
            return prefixMatches.concat(nameMatches, otherMatches);
        }

        function resetAndFocus() {
            searchInput.text = "";
            launcherOverlay.searchQuery = "";
            launcherOverlay.selectedIndex = 0;
            appGrid.positionViewAtBeginning();
            focusTimer.restart();
        }

        function launchApp(entry) {
            if (!entry) return;
            launcherOverlay.isOpen = false;
            if (entry.runInTerminal && entry.command && entry.command.length > 0) {
                Quickshell.execDetached(["/home/moonxplor/.local/bin/kitty"].concat(entry.command));
            } else {
                entry.execute();
            }
        }

        Timer {
            id: focusTimer
            interval: 20
            repeat: false
            onTriggered: searchInput.forceActiveFocus()
        }

        Rectangle {
            id: backdrop
            anchors.fill: parent
            color: "#45000000"
            opacity: launcherOverlay.isOpen ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
        }

        // Click outside the square to dismiss
        MouseArea {
            anchors.fill: parent
            onClicked: launcherOverlay.isOpen = false
        }

        // Centered Squared Popup (460 x 460)
        Rectangle {
            id: launcherSquare
            anchors.centerIn: parent
            width: 460
            height: 460
            radius: 14
            color: "#f21e2326"
            border.color: "#80a7c080"
            border.width: 1.5
            opacity: launcherOverlay.isOpen ? 1.0 : 0.0
            scale: launcherOverlay.isOpen ? 1.0 : 0.94

            Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }

            // Swallow clicks inside the square so it doesn't dismiss
            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // Search Bar Pill
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: 10
                    color: "#253438"
                    border.color: searchInput.activeFocus ? "#a7c080" : "#40a7c080"
                    border.width: 1
                    Behavior on border.color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            text: "󰍉"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 15
                            color: "#a7c080"
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                text: "Search applications..."
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                color: "#7a8478"
                                visible: searchInput.text.length === 0
                            }

                            TextInput {
                                id: searchInput
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                color: "#d3c6aa"
                                selectionColor: "#40a7c080"
                                selectedTextColor: "#eae2cf"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                clip: true
                                focus: true

                                onTextChanged: {
                                    launcherOverlay.searchQuery = text;
                                    launcherOverlay.selectedIndex = 0;
                                    appGrid.positionViewAtBeginning();
                                }

                                Keys.onPressed: event => {
                                    var count = launcherOverlay.filteredApps.length;
                                    if (event.key === Qt.Key_Escape) {
                                        launcherOverlay.isOpen = false;
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        if (count > 0) {
                                            var idx = Math.max(0, Math.min(launcherOverlay.selectedIndex, count - 1));
                                            launcherOverlay.launchApp(launcherOverlay.filteredApps[idx]);
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Down) {
                                        if (count > 0) {
                                            launcherOverlay.selectedIndex = Math.min(count - 1, launcherOverlay.selectedIndex + 4);
                                            appGrid.positionViewAtIndex(launcherOverlay.selectedIndex, GridView.Contain);
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Up) {
                                        if (count > 0) {
                                            launcherOverlay.selectedIndex = Math.max(0, launcherOverlay.selectedIndex - 4);
                                            appGrid.positionViewAtIndex(launcherOverlay.selectedIndex, GridView.Contain);
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Tab) {
                                        if (count > 0) {
                                            launcherOverlay.selectedIndex = (launcherOverlay.selectedIndex + 1) % count;
                                            appGrid.positionViewAtIndex(launcherOverlay.selectedIndex, GridView.Contain);
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Backtab) {
                                        if (count > 0) {
                                            launcherOverlay.selectedIndex = (launcherOverlay.selectedIndex - 1 + count) % count;
                                            appGrid.positionViewAtIndex(launcherOverlay.selectedIndex, GridView.Contain);
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Right && text.length === 0) {
                                        if (count > 0) {
                                            launcherOverlay.selectedIndex = Math.min(count - 1, launcherOverlay.selectedIndex + 1);
                                            appGrid.positionViewAtIndex(launcherOverlay.selectedIndex, GridView.Contain);
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Left && text.length === 0) {
                                        if (count > 0) {
                                            launcherOverlay.selectedIndex = Math.max(0, launcherOverlay.selectedIndex - 1);
                                            appGrid.positionViewAtIndex(launcherOverlay.selectedIndex, GridView.Contain);
                                        }
                                        event.accepted = true;
                                    }
                                }
                            }
                        }

                        Text {
                            visible: searchInput.text.length > 0
                            text: "󰅖"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            color: "#9da9a0"

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    searchInput.text = "";
                                    searchInput.forceActiveFocus();
                                }
                            }
                        }
                    }
                }

                // Applications Grid
                GridView {
                    id: appGrid
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    cellWidth: Math.floor(width / 4)
                    cellHeight: 94
                    model: launcherOverlay.filteredApps

                    delegate: Item {
                        required property var modelData
                        required property int index

                        width: appGrid.cellWidth
                        height: appGrid.cellHeight

                        property bool isSelected: index === launcherOverlay.selectedIndex

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 4
                            radius: 10
                            color: isSelected ? "#35a7c080" : (tileMouse.containsMouse ? "#28353b" : "transparent")
                            border.color: isSelected ? "#a7c080" : (tileMouse.containsMouse ? "#45a7c080" : "transparent")
                            border.width: 1
                            scale: isSelected ? 1.02 : (tileMouse.containsMouse ? 1.01 : 1.0)

                            Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 6

                                IconImage {
                                    Layout.alignment: Qt.AlignHCenter
                                    implicitSize: 38
                                    source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                                    mipmap: true
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name || ""
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                    color: isSelected ? "#eae2cf" : "#d3c6aa"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignTop
                                    maximumLineCount: 2
                                    wrapMode: Text.WordWrap
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: tileMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: launcherOverlay.selectedIndex = index
                                onClicked: launcherOverlay.launchApp(modelData)
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: launcherOverlay.filteredApps.length === 0
                        text: "No matching applications"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        color: "#7a8478"
                    }
                }

                // Footer Status & Shortcuts Hint
                RowLayout {
                    Layout.fillWidth: true
                    implicitHeight: 16

                    Text {
                        text: launcherOverlay.filteredApps.length + " apps"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        color: "#7a8478"
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "↵ Launch  •  ↑↓ Navigate  •  Esc Close"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        color: "#7a8478"
                    }
                }
            }
        }
    }
}
