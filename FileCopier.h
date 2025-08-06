// FileCopier.h
#ifndef FILECOPIER_H
#define FILECOPIER_H

#include <QObject>
#include <QString>
#include <QFile>

class FileCopier : public QObject {
    Q_OBJECT
public:
    explicit FileCopier(QObject *parent = nullptr) : QObject(parent) {}

public slots:
    void copyFile(const QString &source, const QString &destination) {
        QFile::copy(source, destination);
    }
};

#endif // FILECOPIER_H
