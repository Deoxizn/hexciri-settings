#pragma once

// Ported from thegoodkhiid/omarchy-settings (4ea9793), MIT License,
// Copyright (c) 2026 TumiAndrew.

#include <QImage>
#include <QMutex>
#include <QQuickImageProvider>
#include <QString>

// Renders crisp QR codes for `image://qr/wifi?v=N` via libqrencode.
// Keeping the payload inside the provider rather than the image URL ensures
// Wi-Fi passphrases are never exposed in QML URL strings or logs.
class QrImageProvider : public QQuickImageProvider {
public:
    QrImageProvider();

    void setPayload(const QString &payload);
    void clear();
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;

    static QImage renderQrImage(const QString &payload, int targetSize = 320);

private:
    QMutex m_mutex;
    QString m_payload;
};
