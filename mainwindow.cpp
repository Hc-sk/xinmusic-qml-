#include "mainwindow.h"
#include "./ui_mainwindow.h"
#include <QDebug>
#include <QFile>

#include <QDir>
#include <QFile>
#include <QFileInfo>

#include <QMessageBox>

#include <time.h>
#include <QPropertyAnimation>


MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent),
    m_mode(ORDER_MODE),
    m_isshowFlag(false),
    isDragging(false)
    , ui(new Ui::MainWindow)
{
    ui->setupUi(this);
    setWindowTitle("XinMusic");
    m_player = new QMediaPlayer;
    setFixedSize(1020,720);
    setbackground(":/image/【哲风壁纸】AI-AI风景.png");
    initButtons();



    volumeSlider = ui->verticalSlider;
    volumeSlider->setRange(0,100);
    volumeSlider->setValue(50);
    // 创建音频输出
    m_audioOutput = new QAudioOutput(QMediaDevices::defaultAudioOutput());

    // 设置音量
    updateVolume(50);
    m_player->setAudioOutput(m_audioOutput);


   connect(volumeSlider, &QSlider::sliderPressed, this, &MainWindow::onSliderPressed);
   connect(volumeSlider, &QSlider::sliderMoved, this, &MainWindow::updateVolume);
   connect(volumeSlider, &QSlider::sliderReleased, this, &MainWindow::onSliderReleased);

   connect(ui->progressBar, &QSlider::sliderMoved, this, &MainWindow::handleProgressSliderMoved);
   connect(ui->progressBar, &QSlider::sliderReleased, this, &MainWindow::handleProgressSliderReleased);


   m_musicDir = "D:\\musicplay\\musicplay\\music\\";
   laodAppointMusicDir(m_musicDir);
   m_imageDir = "D:\\musicplay\\musicplay\\image\\";
   loadAppointImageDir(m_imageDir);

    srand(time(NULL));
}
void MainWindow::handleProgressSliderMoved(int position)
{
    // 显示当前拖拽到的时间位置
    int second = position;
    int minute = second / 60;
    second %= 60;

    QString mediaPosition;
    mediaPosition.clear();

    if(minute >= 10){
        mediaPosition = QString::number(minute, 10);
    }
    else {
        mediaPosition = "0" + QString::number(minute, 10);
    }

    mediaPosition += ":";
    if(second >= 10){
        mediaPosition += QString::number(second, 10);
    }
    else {
        mediaPosition += "0" + QString::number(second, 10);
    }

    ui->currenttime->setText(mediaPosition);
}

// 添加进度条滑块释放处理函数，实现定位播放
void MainWindow::handleProgressSliderReleased()
{
    // 获取滑块当前位置（单位：秒）
    int position = ui->progressBar->value();
    // 转换为毫秒
    int msecPosition = position * 1000;

    // 检查播放器状态，确保可以设置位置
     if (m_player && m_player->playbackState() != QMediaPlayer::StoppedState)  {
        // 设置媒体播放位置
        m_player->setPosition(msecPosition);

        // 如果播放器处于暂停状态，拖拽后自动继续播放
        if (m_player->playbackState() == QMediaPlayer::PausedState) {
            m_player->play();
            ui->playbtn->setIcon(QIcon(":/icon/stop.png"));
        }
    }
}

void MainWindow::switchBackground() {
    if (m_imagePaths.isEmpty()) {
        QMessageBox::warning(this, "提示", "请先加载图片文件夹");
        return;
    }

    // 切换到下一张图片
    m_currentImageIndex = (m_currentImageIndex + 1) % m_imagePaths.size();
    QString currentImage = m_imagePaths[m_currentImageIndex];

    // 设置新的背景图片
    setbackground(currentImage);


}
void MainWindow::loadAppointImageDir(const QString &filepath) {
    QDir dir(filepath);
    if (!dir.exists()) {
        QMessageBox::warning(this, "文件夹", "文件夹打开失败");
        return;
    }

    // 清空之前的图片列表
    m_imagePaths.clear();
    m_currentImageIndex = 0;

    // 获取目录下所有图片文件（支持常见格式）
    QFileInfoList fileList = dir.entryInfoList(QDir::Files);
    for (const auto &element : fileList) {
        QString suffix = element.suffix().toLower();
        if (suffix == "png" || suffix == "jpg" || suffix == "jpeg" || suffix == "bmp") {
            m_imagePaths.append(element.absoluteFilePath());
        }
    }

    // 如果有图片，设置第一张为背景
    if (!m_imagePaths.isEmpty()) {
        setbackground(m_imagePaths[m_currentImageIndex]);
    } else {
        QMessageBox::warning(this, "图片", "文件夹中没有找到图片文件");
    }
}
void MainWindow::onSliderPressed()
{
    isDragging = true;
}
void MainWindow::onSliderReleased()
{
    isDragging = false;
    // 确保最终值被应用
    updateVolume(volumeSlider->value());
}

void MainWindow::updateVolume(int sliderValue)
{
    // 使用对数转换来调整音量，使其更符合人耳感知
    double volume = (pow(10.0, sliderValue / 30.0) - 1.0) / (pow(10.0, 100.0 / 30.0) - 1.0);
    // 限制音量范围在0-1之间
    volume = qBound(0.0, volume, 1.0);

    m_audioOutput->setVolume(volume);
}

void MainWindow::setbackground(const QString &filname)
{
    QPixmap pixmap(filname);
    QSize windowsize = this->size();
    QPixmap scalePixmax = pixmap.scaled(windowsize, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    QPalette palatte = this->palette();
    palatte.setBrush(QPalette::Window, QBrush(scalePixmax));
    this->setPalette(palatte);
}

void MainWindow::setButtonStyle(QPushButton *button, const QString &filname)
{
    button->setFixedSize(50, 50);
    button->setIcon(QIcon(filname));
    button->setIconSize(QSize(ui->prebtn->width(), ui->prebtn->height()));
    button->setStyleSheet("background-color:transparent");
}

void MainWindow::initButtons()
{
    setButtonStyle(ui->prebtn, ":/icon/prev.png");
    setButtonStyle(ui->playbtn, ":/icon/play.png");
    setButtonStyle(ui->nextbtn, ":/icon/next.png");
    setButtonStyle(ui->modebtn, ":/icon/order.png");
    setButtonStyle(ui->listbtn, ":/icon/music.png");
    setButtonStyle(ui->switchBgBtn, ":/icon/switchbk.png");



    ui->musiclist->hide();

    connect(ui->playbtn, &QPushButton::clicked, this, &MainWindow::handlePlaySlots);
    connect(ui->modebtn, &QPushButton::clicked, this, &MainWindow::handleModeSlots);
    connect(ui->nextbtn, &QPushButton::clicked, this, &MainWindow::handleNextSlots);
    connect(ui->prebtn, &QPushButton::clicked, this, &MainWindow::handlePreSlots);
    connect(ui->listbtn, &QPushButton::clicked, this, &MainWindow::handleListSlots);
    connect(m_player,&QMediaPlayer::positionChanged,this,&MainWindow::handlePositionSlots);
    connect(m_player,&QMediaPlayer::durationChanged,this,&MainWindow::handleDurationSlots);
    connect(ui->verticalSlider,&QSlider::sliderReleased,this,&MainWindow::handleReleasedSlots);
    connect(ui->switchBgBtn, &QPushButton::clicked, this, &MainWindow::switchBackground);
}
void MainWindow::handleReleasedSlots(){
    m_audioOutput->setVolume(ui->verticalSlider->value());
}
void MainWindow::handleDurationSlots(int duration){
    ui->progressBar->setRange(0, duration / 1000);
    int second = duration / 1000;
    int minute = second / 60;
    second %= 60;

    QString mediaDuration;
    mediaDuration.clear();

    // 处理分钟部分
    if(minute >= 10){
        mediaDuration = QString::number(minute, 10);
    }
    else {
        mediaDuration = "0" + QString::number(minute, 10);
    }

    // 处理秒数部分（修正了这里的逻辑错误）
    mediaDuration += ":";
    if(second >= 10){
        mediaDuration += QString::number(second, 10);
    }
    else {
        mediaDuration += "0" + QString::number(second, 10);
    }

    ui->totaltime->setText(mediaDuration);
}

void MainWindow::handlePositionSlots(int position){

    if(!ui->progressBar->isSliderDown())
        ui->progressBar->setValue(position/1000);
    int second = position / 1000;
    int minute = second / 60;
    second %= 60;

    QString mediaDuration;
    mediaDuration.clear();

    // 处理分钟部分
    if(minute >= 10){
        mediaDuration = QString::number(minute, 10);
    }
    else {
        mediaDuration = "0" + QString::number(minute, 10);
    }

    // 处理秒数部分（修正了这里的逻辑错误）
    mediaDuration += ":";
    if(second >= 10){
        mediaDuration += QString::number(second, 10);
    }
    else {
        mediaDuration += "0" + QString::number(second, 10);
    }

    ui->currenttime->setText(mediaDuration);
}

void MainWindow::laodAppointMusicDir(const QString & filepath)
{
    QDir dir(filepath);
    if(!dir.exists()){
        QMessageBox::warning(this,"文件夹","文件夹打开失败");
        return;
    }

    QFileInfoList fileList = dir.entryInfoList(QDir::Files);
    for(const auto &element : fileList){
        if(element.suffix().toLower() == "mp3"){
            QString songName = element.baseName();
            ui->musiclist->addItem(songName);

            // 尝试查找对应的歌词文件
            QString lrcFilePath = filepath + "/" + songName + ".lrc";
            QFile lrcFile(lrcFilePath);

            QString lyrics;
            if(lrcFile.exists() && lrcFile.open(QIODevice::ReadOnly | QIODevice::Text)){
                // 读取歌词文件内容
                QTextStream in(&lrcFile);
                lyrics = in.readAll();
                lrcFile.close();
            } else {
                // 没有歌词文件，设置默认歌词
                lyrics = "轻音乐 - 无歌词";
            }

            // 保存歌词，这里使用QListWidget的itemData保存
            int row = ui->musiclist->count() - 1;
            ui->musiclist->item(row)->setData(Qt::UserRole, lyrics);
        }
    }
    connect(m_player, &QMediaPlayer::positionChanged, this, &MainWindow::updateLyricsDisplay);

    // 选择歌曲时设置当前歌词
    connect(ui->musiclist, &QListWidget::currentRowChanged, [this](int row) {
        if (row >= 0 && row < ui->musiclist->count()) {
            QString lyrics = ui->musiclist->item(row)->data(Qt::UserRole).toString();
            setCurrentMusicLyrics(lyrics);
        }
    });

    if(ui->musiclist->count() > 0)
        ui->musiclist->setCurrentRow(0);
}
void MainWindow::setCurrentMusicLyrics(const QString &lyrics)
{
    currentLyrics = lyrics;
    qDebug() << "歌词内容：" << lyrics;
    parseLyrics(lyrics);

    // 重置歌词显示
    if (!parsedLyrics.isEmpty()) {
        ui->songtext->setText(parsedLyrics[0].second);
        currentLyricIndex = 0;
    }
}

void MainWindow::parseLyrics(const QString &lyrics)
{
    parsedLyrics.clear();
    currentLyricIndex = 0;

    // 处理空歌词情况
    if (lyrics.isEmpty() || lyrics == "轻音乐 - 无歌词") {
        parsedLyrics.append(qMakePair(0, lyrics));
        return;
    }

    // 正则表达式匹配标准LRC格式：[mm:ss.xx]歌词内容
    QRegularExpression re("\\[(\\d+):(\\d+(?:\\.\\d+)?)]\\s*([^\\[]*)");

    QStringList lines = lyrics.split('\n');
    for (const QString &line : lines) {
        QRegularExpressionMatch match = re.match(line);
        if (match.hasMatch()) {
            int minutes = match.captured(1).toInt();
            double seconds = match.captured(2).toDouble();
            QString text = match.captured(3).trimmed();

            if (!text.isEmpty()) {
                int timeMs = minutes * 60000 + static_cast<int>(seconds * 1000);
                parsedLyrics.append(qMakePair(timeMs, text));
            }
        }
    }

    // 排序确保按时间顺序
    std::sort(parsedLyrics.begin(), parsedLyrics.end(),
              [](const QPair<int, QString> &a, const QPair<int, QString> &b) {
                  return a.first < b.first;
              });

    // 如果解析后没有歌词，显示原文本
    if (parsedLyrics.isEmpty()) {
        parsedLyrics.append(qMakePair(0, lyrics));
    }
}
void MainWindow::updateLyricsDisplay(qint64 position)
{
    if (parsedLyrics.isEmpty())
        return;

    // 查找当前应该显示的歌词行
    int index = currentLyricIndex;
    while (index < parsedLyrics.size() - 1 && position >= parsedLyrics[index + 1].first)
        index++;

    while (index > 0 && position < parsedLyrics[index].first)
        index--;

    // 如果歌词行发生变化，则更新显示
    if (index != currentLyricIndex) {
        currentLyricIndex = index;
        ui->songtext->setText(parsedLyrics[index].second);
    }
}
MainWindow::~MainWindow()
{
    delete ui;
}

void MainWindow::handlePlaySlots()
{
    // 如果是首次播放或没有媒体源，加载当前选中的歌曲
    if (m_player->source().isEmpty() || ui->musiclist->currentRow() == -1) {
        if (ui->musiclist->count() > 0) {
            // 如果没有选中项，默认选择第一首
            if (ui->musiclist->currentRow() == -1) {
                ui->musiclist->setCurrentRow(0);
            }
            startPlayMusic(); // 调用原有的启动播放函数
            return;
        } else {
            QMessageBox::warning(this, "提示", "音乐列表为空");
            return;
        }
    }

    // 原有播放/暂停逻辑
    if(m_player->playbackState() == QMediaPlayer::PlayingState){
        m_player->pause();
        ui->playbtn->setIcon(QIcon(":/icon/play.png"));
    }
    else{
        m_player->play();
        ui->playbtn->setIcon(QIcon(":/icon/stop.png"));
    }
}
void MainWindow:: handleModeSlots(){
    if(m_mode==ORDER_MODE){
        m_mode = RANDOM_MODE;
        ui->modebtn->setIcon(QIcon(":/icon/random.png"));
    }
    else if(m_mode == RANDOM_MODE){
        m_mode = CIRCLE_MODE;
        ui->modebtn->setIcon(QIcon(":/icon/circle.png"));
    }
    else if(m_mode == CIRCLE_MODE){
        m_mode = ORDER_MODE;
        ui->modebtn->setIcon(QIcon(":/icon/order.png"));
    }
}

void MainWindow:: handleNextSlots(){
    int currentRow = ui->musiclist->currentRow();
    int nextRow = 0;
    if(m_mode == ORDER_MODE){
        nextRow = (currentRow + 1)%ui->musiclist->count();
    }
    else if(m_mode == RANDOM_MODE){
        int cnt = 0;
        do{
            nextRow = rand()%ui->musiclist->count();
            cnt++;
        }while((currentRow == nextRow)&&cnt<3);
    }
    else if(m_mode == CIRCLE_MODE){
        nextRow = currentRow;
    }
    ui->musiclist->setCurrentRow(nextRow);
    startPlayMusic();
}
void MainWindow:: handlePreSlots(){
    int currentRow = ui->musiclist->currentRow();
    int preRow = 0;
    if(m_mode == ORDER_MODE){
        preRow = (currentRow - 1)%ui->musiclist->count();
        if(preRow<0){
            preRow = ui->musiclist->count()-1;
        }
    }
    else if(m_mode == RANDOM_MODE){
        int cnt =0;
        do{
            preRow = rand() % ui->musiclist->count();
        }while((currentRow == preRow)&&(cnt <= 3));
    }
    else if(m_mode == CIRCLE_MODE){
        preRow = currentRow;
    }
    ui->musiclist->setCurrentRow(preRow);
    startPlayMusic();
}

void MainWindow::startPlayMusic(){
    QString musicname = ui->musiclist->currentItem()->text();
    QString musicAbsPath = m_musicDir + musicname + ".mp3";
    m_player->setSource(QUrl::fromLocalFile(musicAbsPath));
    handlePlaySlots();
}
void MainWindow:: handleListSlots(){
    if(m_isshowFlag == false){
        ui->musiclist->show();
        showAnimation(ui->musiclist);
        m_isshowFlag = true;
    }else{
        hideAnimation(ui->musiclist);
        ui->musiclist->hide();
        m_isshowFlag = false;
    }
}

void MainWindow::showAnimation(QWidget * window){
    QPropertyAnimation animation(window,"pos");
    animation.setDuration(300);
    animation.setStartValue(QPoint(this->width(),0));
    animation.setEndValue(QPoint(this->width()-ui->musiclist->width(),0));
    animation.start();
    QEventLoop loop;
    connect(&animation,&QPropertyAnimation::finished,&loop,&QEventLoop::quit);
    loop.exec();
}
void MainWindow:: hideAnimation(QWidget * window){
    QPropertyAnimation animation(window,"pos");
    animation.setDuration(300);
    animation.setStartValue(QPoint(this->width()-ui->musiclist->width(),0));
    animation.setEndValue(QPoint(this->width(),0));
    animation.start();
    QEventLoop loop;
    connect(&animation,&QPropertyAnimation::finished,&loop,&QEventLoop::quit);
    loop.exec();
}
