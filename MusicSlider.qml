import QtQuick 6.9

Item {
    id: root
    width: 300
    height: 40

    property real progress: 0.0  // 0.0到1.0之间的进度值
    property bool seeking: false // 标记用户是否正在拖动滑块

    // 背景轨道
    Rectangle {
        id: track
        width: root.width
        height: 4
        radius: 2
        color: "#333333"
        anchors.verticalCenter: root.verticalCenter
    }

    // 已播放进度条
    Rectangle {
        id: progressBar
        width: track.width * root.progress
        height: track.height
        radius: track.radius
        color: "#1E88E5"
        anchors.verticalCenter: track.verticalCenter
        anchors.left: track.left
    }

    // 滑块
    Rectangle {
        id: handle
        width: 16
        height: 16
        radius: 8
        color: "white"
        border.color: "#1E88E5"
        border.width: 2
        anchors.verticalCenter: track.verticalCenter
        x: track.x + (track.width * root.progress) - (width / 2)

        // 拖动功能
        MouseArea {
            id: handleMouseArea
            anchors.fill: parent
            preventStealing: true

            onPressed: {
                root.seeking = true; // 开始拖动
            }

            onPositionChanged: {
                if (pressed) {
                    // 计算新的进度位置
                    var handlePos = mapToItem(track, mouseX, mouseY);
                    var newPosition = Math.max(0, Math.min(1, handlePos.x / track.width));
                    root.progress = newPosition;

                    // 更新播放位置（通过外部接口）
                    if (mediaPlayer) {
                        mediaPlayer.position = newPosition * mediaPlayer.duration;
                    }
                }
            }

            onReleased: {
                root.seeking = false; // 结束拖动
            }
        }
    }

    // 自动更新进度（当没有用户拖动时）
    Connections {
        target: mediaPlayer // 假设媒体播放器对象名为mediaPlayer
        function onPositionChanged() {
            if (!root.seeking && mediaPlayer.duration > 0) {
                root.progress = mediaPlayer.position / mediaPlayer.duration;
            }
        }
    }
}
