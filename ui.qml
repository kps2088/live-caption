/* ================= ui.qml ================= */

import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15

Window {
    id: root
    width: 900
    height: 220
    visible: true
    flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"

    /* ================= 배경 ================= */
    Rectangle {
        anchors.fill: parent
        radius: 8
        color: AppState.theme === "dark" ? "black" : "white"
        opacity: AppState.backgroundOpacity

        MouseArea {
            anchors.fill: parent
            onPressed: root.startSystemMove()
        }
    }

    /* ================= 자막 ================= */
    Text {
        id: subtitle
        anchors.centerIn: parent
        width: parent.width - 40
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        color: AppState.theme === "dark" ? "white" : "black"
        font.pixelSize: AppState.fontSize
        text: "자막 표시 테스트"

        Connections {
            target: AppState
            function onSubtitleChanged(t) {
                subtitle.text = t
            }
        }

        Connections {
            target: AppState
            function onThemeChanged(theme) {
                // theme 변경 시 자동 갱신
            }
        }
    }

    /* ================= Hover 감지 영역 (상단) ================= */
    Rectangle {
        id: hoverTrigger
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 76
        color: "transparent"

        HoverHandler {
            id: topHover
        }
    }

    /* ================= 제어바 ================= */
    Rectangle {
        id: controlBar
        z: 11
        width: 800
        height: 56
        radius: 16
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20
        color: AppState.theme === "dark" ? "#1f1f1f" : "#f0f0f0"
        
        HoverHandler {
            id: barHover
        }

        property bool active: topHover.hovered || barHover.hovered || langCombo.popup.visible

        opacity: active ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation { duration: 160 }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            ComboBox {
                id: langCombo
                Layout.preferredWidth: 100
                model: AppState.languages && AppState.languages.length > 0 ? AppState.languages : [{label: "언어 선택", value: ""}]
                textRole: "label"
                valueRole: "value"
                currentIndex: 0

                onActivated: {
                    if (currentValue !== "") {
                        AppState.setSelectedLanguage(currentValue)
                    }
                }
            }

            RowLayout {
                spacing: 8
                
                Slider {
                    id: fontSizeSlider
                    Layout.preferredWidth: 120
                    from: 12
                    to: 40
                    value: AppState.fontSize
                    onMoved: AppState.setFontSize(value)
                    
                    handle: Rectangle {
                        x: fontSizeSlider.leftPadding + fontSizeSlider.visualPosition * (fontSizeSlider.availableWidth - width)
                        y: fontSizeSlider.topPadding + fontSizeSlider.availableHeight / 2 - height / 2
                        implicitWidth: 16
                        implicitHeight: 16
                        radius: 8
                        color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                    }
                }
                
                Text {
                    text: Math.round(fontSizeSlider.value)
                    color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                    font.pixelSize: 12
                    Layout.preferredWidth: 30
                }
            }

            RowLayout {
                spacing: 8
                
                Slider {
                    id: opacitySlider
                    Layout.preferredWidth: 120
                    from: 1.0
                    to: 0.0
                    stepSize: 0.01
                    value: AppState.backgroundOpacity
                    onMoved: AppState.setOpacity(value)
                    
                    handle: Rectangle {
                        x: opacitySlider.leftPadding + opacitySlider.visualPosition * (opacitySlider.availableWidth - width)
                        y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                        implicitWidth: 16
                        implicitHeight: 16
                        radius: 8
                        color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                    }
                }
                
                Text {
                    text: (Math.round(opacitySlider.value * 100)) + "%"
                    color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                    font.pixelSize: 12
                    Layout.preferredWidth: 30
                }
            }

            Button {
                text: AppState.theme === "dark" ? "☀" : "🌙"
                hoverEnabled: false
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                background: Rectangle {
                    color: "transparent"
                    border.width: 0
                }
                contentItem: Text {
                    text: parent.text
                    color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
                onClicked: AppState.toggleTheme()
            }

            Item {
                Layout.fillWidth: true
            }

            // 최소화, 전체화, 종료 버튼을 별도의 Layout으로 묶음
            RowLayout {
                spacing: 4
                
                Button {
                    text: "−"
                    hoverEnabled: false
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    background: Rectangle {
                        color: "transparent"
                        border.width: 0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                        font.pixelSize: 18
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                    onClicked: root.showMinimized()
                }

                Button {
                    id: maximizeBtn
                    text: root.visibility === Window.Maximized ? "❐" : "☐"
                    hoverEnabled: false
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    background: Rectangle {
                        color: "transparent"
                        border.width: 0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                    onClicked: {
                        if (root.visibility === Window.Maximized) {
                            root.showNormal()
                        } else {
                            root.showMaximized()
                        }
                    }

                    Connections {
                        target: root
                        function onVisibilityChanged() {
                            maximizeBtn.text = root.visibility === Window.Maximized ? "❐" : "☐"
                        }
                    }
                }

                Button {
                    text: "✕"
                    hoverEnabled: false
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    background: Rectangle {
                        color: "transparent"
                        border.width: 0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: AppState.theme === "dark" ? "#ffffff" : "#000000"
                        font.pixelSize: 16
                    }
                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                    onClicked: Qt.quit()
                }
            }
        }
    }

    /* ================= Resize Handles ================= */
    // 우측 하단 모서리
    Rectangle {
        width: 16
        height: 16
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        color: "transparent"
        z: 20
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.SizeFDiagCursor
            onPressed: root.startSystemResize(Qt.RightEdge | Qt.BottomEdge)
        }
    }

    // 우측 모서리
    Rectangle {
        width: 8
        height: parent.height
        anchors.right: parent.right
        anchors.top: parent.top
        color: "transparent"
        z: 20
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.SizeHorCursor
            onPressed: root.startSystemResize(Qt.RightEdge)
        }
    }

    // 하단 모서리
    Rectangle {
        width: parent.width
        height: 8
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        color: "transparent"
        z: 20
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.SizeVerCursor
            onPressed: root.startSystemResize(Qt.BottomEdge)
        }
    }
}
