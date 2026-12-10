#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    QGuiApplication app(argc, argv);
    QGuiApplication::setOrganizationName(QStringLiteral("qml-learning"));
    QGuiApplication::setApplicationName(QStringLiteral("BindingsLab"));

    QQmlApplicationEngine engine;

    // 启动流程，加载BindingsLab模块中名为Main的QML类型
    engine.loadFromModule("BindingsLab", "Main");

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    return app.exec();
}