#pragma once
#include <QObject>
#include <QFile>
#include <QTextStream>

class FileManager : public QObject {
    Q_OBJECT
public:
    explicit FileManager(QObject* parent = nullptr) : QObject(parent) {}

    Q_INVOKABLE bool saveToFile(const QString &fileName, const QString &content) {
        QFile file(fileName);
        if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
            return false;
        QTextStream out(&file);
        out << content;
        file.close();
        return true;
    }
};
