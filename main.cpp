#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <FileCopier.h>




int main(int argc, char *argv[])
{
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
#endif
    QGuiApplication app(argc, argv);

     qputenv("QML_XHR_ALLOW_FILE_READ", "1"); // 添加这一行

    QQmlApplicationEngine engine;

     FileCopier fileCopier;
     engine.rootContext()->setContextProperty("fileCopier", &fileCopier);

    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);
    engine.load(url);
    return app.exec();
}
