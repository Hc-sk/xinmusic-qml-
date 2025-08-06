import QtQuick 6.9

Rectangle {
    id: lyricsBox
    width: parent.width / 3
    height: parent.height / 4
    anchors.centerIn: parent
    color: "transparent"
    border.color: "transparent"

    // 添加属性接收歌词文本
    property alias currentLyric: lyricsText.text

    Text {
        id: lyricsText
        anchors.centerIn: parent
        font.pixelSize: 24  // 稍大字体
        color: "white"
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        style: Text.Outline  // 添加描边效果
        styleColor: "black"
        font.bold: true  // 加粗字体
    }
}
