#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QPushButton>
#include <QString>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QAudioFormat>
#include <QAudioDevice>
#include <QMediaDevices>
#include <QSlider>

QT_BEGIN_NAMESPACE
namespace Ui {
class MainWindow;
}

enum PLAYMODE{
    ORDER_MODE,
    RANDOM_MODE,
    CIRCLE_MODE
};

QT_END_NAMESPACE

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    MainWindow(QWidget *parent = nullptr);
    ~MainWindow();

public slots:
    void handlePlaySlots();
    void handleModeSlots();
    void handleNextSlots();
    void handlePreSlots();
    void handleListSlots();
    void handlePositionSlots(int postition);
    void handleDurationSlots(int duration);
    void handleReleasedSlots();
    void updateVolume(int sliderValue);
    void onSliderPressed();
    void onSliderReleased();
    void updateLyricsDisplay(qint64 position);
    void switchBackground();
    void handleProgressSliderMoved(int position);
    void handleProgressSliderReleased();
private:
    void setbackground(const QString & filname);
    void setButtonStyle(QPushButton * button,const QString & filname);
    void initButtons();
    void setSpeakerAsOutput();
    void handleAudioOutputError();
    void laodAppointMusicDir(const QString & filepath);
    void loadAppointImageDir(const QString & filepath);
    void startPlayMusic();
    void showAnimation(QWidget * window);
    void hideAnimation(QWidget * window);
    void setCurrentMusicLyrics(const QString &lyrics);
    void parseLyrics(const QString &lyrics);
private:
    Ui::MainWindow *ui;
    QMediaPlayer * m_player;
    QAudioOutput* m_audioOutput;
    PLAYMODE m_mode;
    QString m_musicDir;
    QString m_imageDir;
    bool m_isshowFlag;
    QSlider *volumeSlider;
    int isDragging;
    QString currentLyrics;
    QList<QPair<int, QString>> parsedLyrics; // 解析后的歌词列表：时间(毫秒)和对应歌词
    int currentLyricIndex;
    int m_currentImageIndex;
    QList<QString> m_imagePaths;
};
#endif // MAINWINDOW_H
