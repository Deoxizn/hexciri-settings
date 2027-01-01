QT += core gui qml quick quickcontrols2 concurrent network dbus testlib
CONFIG += c++17 testcase link_pkgconfig
PKGCONFIG += libqrencode
TARGET = hexciri-settings_tests
TEMPLATE = app

INCLUDEPATH += ../src

HEADERS += ../src/avatarprovider.h ../src/backend.h ../src/store.h ../src/statewatcher.h ../src/hyprconf.h ../src/monitorlayout.h ../src/nmsecrets.h ../src/qrprovider.h ../src/proc.h ../src/theme.h ../src/translator.h
SOURCES += hexciri-settings_tests.cpp ../src/avatarprovider.cpp ../src/backend.cpp ../src/store.cpp ../src/statewatcher.cpp ../src/extras.cpp ../src/features.cpp ../src/system.cpp ../src/software.cpp ../src/appimages.cpp ../src/sync.cpp ../src/hyprconf.cpp ../src/monitorlayout.cpp ../src/nmsecrets.cpp ../src/qrprovider.cpp ../src/hexciri.cpp ../src/proc.cpp \
    ../src/theme.cpp ../src/translator.cpp
DEFINES += SRCDIR=\\\"$$PWD\\\"
