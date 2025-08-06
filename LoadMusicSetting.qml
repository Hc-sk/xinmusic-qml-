    import QtQuick 6.9
    import QtQuick.Controls 6.9
    import QtQuick.Dialogs 6.3
    import QtMultimedia 6.9
    import QtQuick.Layouts 6.9
    import QtCore 6.9
    import "translations.js" as Translation


 Page{
        id: loadmusicpage
        visible: true



        // 存储选中的歌曲路径
        property string selectedSongPath: ""

        // 目标文件夹路径 - 修改为您需要的路径
        property string destPath: ""
        property string currentLanguage:  mainWindow.currentLanguage

        // 本地翻译函数
        function tr(key) {
            return Translation.tr(currentLanguage, key)
        }



        // 文件选择对话框
        FileDialog {
            id: songfileDialog
            title: "选择MP3文件"
            nameFilters: ["MP3文件 (*.mp3)"]
            currentFolder: StandardPaths.writableLocation(StandardPaths.MusicLocation)

            onAccepted: {
                // 获取选中的文件路径
                selectedSongPath = selectedFile.toString().replace(/^(file:\/{3})|(qrc:\/{2})|(http:\/{2})/,"")
                var fileName = selectedSongPath.split("/").pop()
                destPath = folderModel.folder.toString().replace(/^file:\/{3}/i, "") + "/" + fileName;
                fileCopier.copyFile(selectedSongPath, destPath);
            }
        }

        FileDialog {
            id: lyricfileDialog
            title: "选择LRC文件(注意歌词名字要与歌曲名字相同)"
            nameFilters: ["LRC文件 (*.lrc)"]
            currentFolder: StandardPaths.writableLocation(StandardPaths.MusicLocation)

            onAccepted: {
                // 获取选中的文件路径
                selectedSongPath = selectedFile.toString().replace(/^(file:\/{3})|(qrc:\/{2})|(http:\/{2})/,"")
                var fileName = selectedSongPath.split("/").pop()
                destPath = folderModel.folder.toString().replace(/^file:\/{3}/i, "") + "/" + fileName;
                fileCopier.copyFile(selectedSongPath, destPath);
            }
        }


        ColumnLayout {
            anchors.centerIn: parent
            spacing: 20

            Button {
                id:songbutton
                text: tr("loadsong")
                width: 200
                height: 50
                onClicked: {
                    console.log("打开文件选择对话框")
                    songfileDialog.open()
                }
            }

            Button {
                id:lyricbutton
                text: tr("loadlyric")
                width: 200
                height: 50
                onClicked: {
                    console.log("点击了加载歌词按钮")
                    lyricfileDialog.open()
                }
            }

        }


    }
