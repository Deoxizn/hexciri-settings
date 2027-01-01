// Ported from thegoodkhiid/omarchy-settings (4ea9793), MIT License,
// Copyright (c) 2026 TumiAndrew.

#include "qrprovider.h"

#include <QColor>
#include <QMutexLocker>
#include <QPainter>
#include <algorithm>
#include <qrencode.h>

QrImageProvider::QrImageProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}

void QrImageProvider::setPayload(const QString &payload) {
    QMutexLocker lock(&m_mutex);
    m_payload = payload;
}

void QrImageProvider::clear() {
    QMutexLocker lock(&m_mutex);
    m_payload.clear();
}

QImage QrImageProvider::renderQrImage(const QString &payload, int targetSize) {
    if (payload.isEmpty())
        return {};

    const QByteArray utf8 = payload.toUtf8();
    QRcode *qr = QRcode_encodeString(utf8.constData(), 0, QR_ECLEVEL_M, QR_MODE_8, 1);
    if (!qr || qr->width <= 0) {
        if (qr)
            QRcode_free(qr);
        return {};
    }

    // Standard 4-module quiet zone around the QR matrix for reliable scanning.
    constexpr int quietZone = 4;
    const int modules = qr->width + quietZone * 2;
    const int requested = targetSize > 0 ? targetSize : 320;
    const int scale = std::max(1, requested / modules);
    const int imageSize = modules * scale;

    QImage img(imageSize, imageSize, QImage::Format_RGB32);
    img.fill(Qt::white);

    QPainter painter(&img);
    painter.setPen(Qt::NoPen);
    painter.setBrush(Qt::black);

    for (int y = 0; y < qr->width; ++y) {
        const unsigned char *row = qr->data + y * qr->width;
        for (int x = 0; x < qr->width; ++x) {
            if (row[x] & 1) {
                painter.drawRect((x + quietZone) * scale, (y + quietZone) * scale, scale, scale);
            }
        }
    }
    painter.end();
    QRcode_free(qr);
    return img;
}

QImage QrImageProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize) {
    Q_UNUSED(id);
    QString payload;
    {
        QMutexLocker lock(&m_mutex);
        payload = m_payload;
    }

    const int dim = requestedSize.isValid() && std::max(requestedSize.width(), requestedSize.height()) > 0
                        ? std::max(requestedSize.width(), requestedSize.height())
                        : 320;
    const QImage img = renderQrImage(payload, dim);
    if (size)
        *size = img.size();
    return img;
}
