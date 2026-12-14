#include <QApplication>
#include <QSettings>
int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    QSettings s;
    return app.exec();
}
