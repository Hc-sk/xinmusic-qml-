import QtQuick 6.9
import QtQuick.Controls 6.9
import QtMultimedia 6.9
import QtQuick.Layouts 6.9
import Qt.labs.folderlistmodel 6.9
import QtQuick.Dialogs 6.9
import "D:\\qt\\musicplay2\\MusicButton.qml"
import "D:\\qt\\musicplay2\\MusicSlider.qml"
import "D:\\qt\\musicplay2\\MusicVolumeSlider.qml"
import "D:\\qt\\musicplay2\\LyricModel.qml"
import "translations.js" as Translation


ApplicationWindow {
    id: mainWindow
    objectName: "mainWindow"
    width: 1020
    height: 720
    visible: true
    title: "XMusic"



    // 背景图
    Image {
        id: bg1
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        smooth: true
        source: 'image/【哲风壁纸】AI-AI风景.png'
        opacity: 0.9
    }

    property int playlistIndex: 0  //音乐列表索引
    property bool isPlaying: false
    property string order_mode: "order"
    property string rand_mode: "random"
    property string circle_mode: "circle"
    property string m_mode: order_mode
    property var lyrics: []  // 存储歌词数据
    property int currentLyricIndex: -1  // 当前显示的歌词行索引
    property string currentLyric: ""  // 当前显示的歌词文本
    property string lyricPath: ""  // 歌词文件路径
    property string currentLanguage: "zh"


    // 本地翻译函数
    function tr(key) {
        return Translation.tr(currentLanguage, key)
    }

    // 语言改变信号
    signal languageChanged(string language)

    onLanguageChanged: {
            // 更新按钮提示文本
            settingButton.toolTipText = tr("settings")
            preButton.toolTipText = tr("lastmusic")
            playButton.toolTipText = tr("playmusic")
            nextButton.toolTipText = tr("playnextmusic")
        if (m_mode === order_mode) {
               orderButton.toolTipText = tr("order_mode")
           } else if (m_mode === rand_mode) {
               orderButton.toolTipText = tr("rand_mode")
           } else if (m_mode === circle_mode) {
               orderButton.toolTipText = tr("circle_mode")
           }
            musicButton.toolTipText = tr("showPlaylist")

            // 更新警告文本
            warningText.text = tr("emptyPlaylist")
        }




    StackView {
           id: stackView
           anchors.centerIn: parent
           anchors.verticalCenterOffset: -30
           width:parent.width / 3
           height:parent.height / 3

           onCurrentItemChanged: {
                       if (currentItem && currentItem.objectName === "settingPage") {
                           // 连接设置页面的语言改变信号
                           currentItem.languageChanged.connect(handleLanguageChange)
                       }
                   }
       }
    Item {
        id: overlayContainer
        anchors.fill: parent
        z: 1000 // 高于其他所有元素
    }
    MusicButton {
          id: settingButton
          iconSource: "icon/setting.png"
          toolTipText: tr("settings")
          anchors.left: parent.left
          anchors.top: parent.top
          anchors.leftMargin: 20  // 距离左边 20 像素
          anchors.topMargin: 20   // 距离顶部 20 像素
          width: 40
          height: 40
          onClicked: {
              console.log("设置按钮被点击");
              if (stackView.currentItem && stackView.currentItem.objectName === "settingPage") {
                        stackView.popCurrentItem({transition:ViewTransition.LeftToRight})
                    } else {
                        stackView.push("Setting.qml",{
                                       "objectName": "settingPage"
                                       })
                    }

                  }
          }

    // 处理语言改变
      function handleLanguageChange(lang) {
          currentLanguage = lang
          languageChanged(lang) // 触发全局语言改变信号
      }

    // 音乐播放器按钮组
    RowLayout {
        id: buttonLayout
        anchors {
            bottom: parent.bottom
            bottomMargin: 150
            horizontalCenter: parent.horizontalCenter
        }
        spacing: 25

        MusicButton {
            id: preButton
            iconSource: "icon/prev.png"
            toolTipText:tr("lastmusic")

            onClicked: {
               playpremusic();
            }
        }
        MusicButton {
            id: playButton
            iconSource: "icon/play.png"
            toolTipText: tr("playmusic")

            onClicked: {
                playmusic();
              }
            }

        MusicButton {
            id: nextButton
            iconSource: "icon/next.png"
            toolTipText: tr("playnextmusic")

            onClicked: {
               playnextmusic();
            }
        }

        MusicButton {
            id: orderButton
            iconSource: "icon/order.png"
            toolTipText: tr("order_mode")
            onClicked: {
                if (m_mode === order_mode) {
                    m_mode = rand_mode;
                   orderButton.toolTipText = tr("rand_mode");
                   orderButton.iconSource = "icon/random.png";
                } else if (m_mode === rand_mode) {
                    m_mode = circle_mode;
                    orderButton.toolTipText = tr("circle_mode");
                    orderButton.iconSource = "icon/circle.png";
                } else if (m_mode === circle_mode) {
                    m_mode = order_mode;
                   orderButton.toolTipText = tr("order_mode");
                    orderButton.iconSource = "icon/order.png";
                }
            }
        }


        MusicButton {
            id: musicButton
            iconSource: "icon/music.png"
            toolTipText: tr("showPlaylist")
            onClicked:{
                if (stackView.currentItem && stackView.currentItem.objectName === "loadmusicpage") {
                    stackView.popCurrentItem({
                        transition: ViewTransition.TopToBottom
                    });
                } else {
                    stackView.push("LoadMusicSetting.qml", {
                        objectName: "loadmusicpage"
                    }, {
                        transition: ViewTransition.BottomToTop
                    });
                }

            }
        }

    }
    Rectangle {
            id: warningBox
            width: parent.width
            height: parent.height
            color: "transparent"
            visible: false

            Rectangle {
                width: 300
                height: 150
                color: "white"
                radius: 10
                anchors.centerIn: parent

                Text {
                    id: warningText
                    anchors.centerIn: parent
                    text: tr("emptyPlaylist")
                    font.bold: true
                    font.pixelSize: 20
                    color: "red"
                }

                Button {
                    text: tr("close")
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    onClicked: warningBox.visible = false;
                }
            }
        }

    function playmusic(){
        if (isPlaying) {
            mediaPlayer.pause();
            playButton.iconSource = "icon/play.png";
            isPlaying = false
        } else {
            mediaPlayer.play();
            playButton.iconSource = "icon/stop.png";
            isPlaying = true
        }
    }
    function playpremusic(){
        if(m_mode === order_mode){
            playlistIndex = (playlistIndex - 1 + folderModel.count) % folderModel.count;
        }else if(m_mode === circle_mode){
            playlistIndex = musicListView.currentIndex;
        }else if(m_mode === rand_mode){
            var randomIndex,cnt
            do{
            randomIndex = Math.floor(Math.random() * 100 % folderModel.count);
            cnt++;
            }while(randomIndex === playlistIndex && cnt < 3)
            playlistIndex = randomIndex;
        }
        mediaPlayer.source = folderModel.get(playlistIndex,"fileUrl");
        mediaPlayer.play();
        playButton.iconSource = "icon/stop.png";
        isPlaying = true
        musicListView.currentIndex = playlistIndex;

        loadLyrics();
    }
    function playnextmusic(){
        if(m_mode === order_mode){
            playlistIndex = (playlistIndex + 1 ) % folderModel.count;
        }else if(m_mode === circle_mode){
            playlistIndex = musicListView.currentIndex;
        }else if(m_mode === rand_mode){
            var randomIndex,cnt
            do{
            randomIndex = Math.floor(Math.random() * 100 % folderModel.count);
            cnt++;
            }while(randomIndex === playlistIndex && cnt < 3)
            playlistIndex = randomIndex;
        }
        mediaPlayer.source = folderModel.get(playlistIndex,"fileUrl");
        mediaPlayer.play();
        playButton.iconSource = "icon/stop.png";
        isPlaying = true
        musicListView.currentIndex = playlistIndex;

        loadLyrics();
    }

    // 加载歌词文件
    function loadLyrics() {
        lyrics = []; // 清空当前歌词
        currentLyricIndex = -1;
        currentLyric = "";

        // 获取当前音乐文件路径
        var musicPath = mediaPlayer.source.toString();
        // 替换扩展名为.lrc
        lyricPath = musicPath.replace(/\.[^/.]+$/, "") + ".lrc";

        // 使用XMLHttpRequest读取歌词文件
        var xhr = new XMLHttpRequest();
        xhr.open("GET", lyricPath);
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    parseLyrics(xhr.responseText);
                } else {
                    // 如果没有歌词文件，显示音乐文件名
                    var fileName = musicPath.substring(musicPath.lastIndexOf('/') + 1);
                    fileName = fileName.substring(0, fileName.lastIndexOf('.'));
                    lyrics = [{ time: 0, text: fileName }];
                    currentLyric = fileName; // 设置当前歌词
                }
            }
        };
        xhr.send();
    }

        // 解析歌词内容
        function parseLyrics(lyricText) {
            lyrics = []; // 清空原有歌词

            // 按行分割歌词
            var lines = lyricText.split('\n');

            // 正则表达式匹配时间标签和歌词内容
            var regex = /\[(\d{2}):(\d{2})\.(\d{2,3})\](.*)/;

            for (var i = 0; i < lines.length; i++) {
                var line = lines[i].trim();
                var match = regex.exec(line);

                if (match) {
                    var minutes = parseInt(match[1]);
                    var seconds = parseInt(match[2]);
                    var milliseconds = parseInt(match[3]);

                    // 计算总毫秒数
                    var time = minutes * 60000 + seconds * 1000 + milliseconds;

                    // 添加到歌词数组
                    lyrics.push({
                        time: time,
                        text: match[4].trim()
                    });
                }
            }
            // 按时间排序歌词
            lyrics.sort(function(a, b) {
                return a.time - b.time;
            });
    }
        // 更新当前歌词
        function updateLyrics(position) {
        if (lyrics.length === 0) return;

        // 查找当前应该显示的歌词行
        for (var i = lyrics.length - 1; i >= 0; i--) {
            if (position >= lyrics[i].time) {
                if (currentLyricIndex !== i) {
                    currentLyricIndex = i;
                    currentLyric = lyrics[i].text;
                }
                return;
            }
        }

        // 如果没有找到匹配的歌词行，显示第一行
        if (currentLyricIndex !== 0) {
            currentLyricIndex = 0;
            currentLyric = lyrics[0].text;
        }
    }


    RowLayout{
        anchors {
               bottom: buttonLayout.top
               bottomMargin: 20
               horizontalCenter: parent.horizontalCenter
           }
            // 音乐滑动条
            MusicSlider {
                id: musicSlider

            }
        Text {
            id: musicduration
            text: millisecondsToString(mediaPlayer.position) + " / " + millisecondsToString(mediaPlayer.duration)
            width: contentWidth
            height: parent.height
            font.pixelSize: 18
            color: "white"
            font.bold: true
        }
    }

        // 显示歌词
         LyricModel {
        id: lyricDisplay
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -30


        // 将当前歌词传递给LyricModel组件
        Binding {
            target: lyricDisplay
            property: "currentLyric"
            value: mainWindow.currentLyric
        }
    }

    // 音量大小滑条
    MusicVolumeSlider {
        anchors {
            right: parent.right
            rightMargin: 20
            verticalCenter: buttonLayout.verticalCenter
        }
    }

    // 音乐播放列表
    ListView {
        id: musicListView
        width: 300
        height: 200
        anchors {
            top: parent.top
            right: parent.right
        }

        model: folderModel

        // 背景矩形
        Rectangle {
            id: backgroundRect
            width: parent.width
            height: parent.height
            radius: 10
            color: "transparent"

        }

        delegate: Item {
            id: itemDelegate
            width: musicListView.width
            height: 50

            property bool isSelected: ListView.isCurrentItem

            Rectangle {
                id: background
                width: parent.width
                height: parent.height
                radius: 2
                color: isSelected ? "#4a86e8" : "#f8f9fa"
                border.color: isSelected ? "#3a76d8" : "#e0e0e0"
                border.width: 1

                Text {
                    anchors {
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        leftMargin: 15
                    }
                    text: model.fileName
                    font.pixelSize: 16
                    color: isSelected ? "white" : "#333333"
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    musicListView.currentIndex = index;
                    var fileUrl = folderModel.get(musicListView.currentIndex,"fileUrl");
                    mediaPlayer.source = fileUrl;
                    mediaPlayer.play();
                    isPlaying = true;
                    playButton.iconSource = "icon/stop.png";

                    loadLyrics();
                }
            }
        }
    }

    AudioOutput {
        id: audioOutput
        volume: 0.5
    }

    MediaPlayer {
        id: mediaPlayer
        audioOutput: audioOutput

        onPositionChanged: function(position) {
            updateLyrics(position);
        }

        onSourceChanged: {
            if (source) {
                loadLyrics();
            }
        }


        onPlaybackStateChanged: {
           if (playbackState === MediaPlayer.StoppedState &&
               mediaPlayer.position > 0 &&
               mediaPlayer.position === mediaPlayer.duration)
           {
               playnextmusic();// 实现你的下一首
           }
        }
    }

    // 加载文件夹中的音乐文件
    FolderListModel {
        id: folderModel
        folder: "file:///D:/qt/musicplay2/music"
        nameFilters: ["*.mp3", "*.wav", "*.ogg", "*.flac"]

        onStatusChanged: {
            if (folderModel.status == FolderListModel.Ready){
                if (folderModel.count > 0) {
                    playlistIndex = 0;
                    mediaPlayer.source = folderModel.get(0,"fileUrl");
                    musicListView.currentIndex = 0;
                    loadLyrics();
                } else {
                    warningBox.visible = true;
             }
            }
        }
    }

    function millisecondsToString(time) {
        var milliseconds = time;
        var minutes = Math.floor(milliseconds / 60000);
        milliseconds -= minutes * 60000;
        var seconds = milliseconds / 1000;
        seconds = Math.round(seconds);
        if (seconds < 10)
            return minutes + ":0" + seconds;
        else
            return minutes + ":" + seconds;
    }
}
