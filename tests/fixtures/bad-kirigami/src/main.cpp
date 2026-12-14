#include <QApplication>
#include <QSettings>
int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    QSettings s;
    return app.exec();
}
// fixture lines for lint rules (never compiled)
#include <KLocalizedString>
static const QString s1 = i18nc("@actoin:button", "Typo marker");
static const QString s2 = i18nc("@tooltip", "Not a major marker");
// KF5 leftover: target_link_libraries(x KF5::I18n)
