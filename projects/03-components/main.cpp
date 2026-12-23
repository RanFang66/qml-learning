#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    QGuiApplication app(argc, argv);
    QGuiApplication::setOrganizationName(QStringLiteral("qml-learning"));
    QGuiApplication::setApplicationName(QStringLiteral("ComponentGallery"));

    QQmlApplicationEngine engine;

    engine.loadFromModule("ComponentGallery", "Main");

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    return app.exec();
}
