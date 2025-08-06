import QtQuick 2.15
import QtMultimedia 6.4
import QtQuick 6.9
import QtQuick.Controls
import QtMultimedia 6.9
import QtQuick.Layouts 6.9


    Slider {
        id: volumeSlider

            orientation: Qt.Vertical
            width: 50
            height:100

        from:0
        to:1
        value: 0.5

        onValueChanged: {
            // 对数映射：0~100 -> 0~1
            var logVolume = Math.log10(value + 1) / Math.log10(101);
            audioOutput.volume = logVolume;
            console.log("当前的音量为"+audioOutput.volume)
        }
    }

