import QtQuick 6.9
import QtQuick.Controls 6.9
import QtQuick.Layouts  6.9

RoundButton {
    id: root
    width: 50
    height: 50

    property string iconSource: ""
    property string toolTipText: ""

    // 设置布局首选大小
    Layout.preferredWidth: 50
    Layout.preferredHeight: 50

    background: Rectangle {
        color: "transparent"
        radius: width / 2
    }

    // 修改为PreserveAspectFit，防止图标拉伸
    contentItem: Image {
        source: root.iconSource
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
    }

    ToolTip.visible: hovered
    ToolTip.text: root.toolTipText
}

