import QtQuick 6.9
import QtQuick.Controls 6.9
import QtQuick.Layouts 6.9
import Qt.labs.folderlistmodel 6.9
import QtQuick.Dialogs 6.9
import "translations.js" as Translation


Page {
    id: settingPage




    // 当前语言状态
     property string currentLanguage:  mainWindow.currentLanguage


    // 本地翻译函数
    function tr(key) {
        return Translation.tr(currentLanguage, key)
    }

    // 语言改变信号
    signal languageChanged(string language)


    // 布局容器
    ColumnLayout {
        anchors.centerIn: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 20

        // 切换语言按钮和下拉菜单
        Button {
            id: languageButton
            text: tr("changeLanguage")
            implicitWidth: 200
            implicitHeight: 40

            onClicked: languageMenu.open()

            Menu {
                id: languageMenu
                modal: true
                y: parent.height + 5

                MenuItem {
                    text: "中文"
                    onClicked: {
                        currentLanguage = "zh"
                        settingPage.languageChanged("zh")
                    }
                }

                MenuItem {
                    text: "English"
                    onClicked: {
                        currentLanguage = "en"
                        settingPage.languageChanged("en")
                    }
                }
            }
        }
    }

    // 监听语言变化并刷新UI
    onLanguageChanged: {
        languageButton.text =  tr("changeLanguage")
    }
}
