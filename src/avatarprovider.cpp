// Ported from thegoodkhiid/omarchy-settings (4ea9793), MIT License,
// Copyright (c) 2026 TumiAndrew.

#include "avatarprovider.h"

#include <QFileInfo>
#include <QMutexLocker>
#include <QPainter>
#include <QPainterPath>
#include <algorithm>

AvatarImageProvider::AvatarImageProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}

void AvatarImageProvider::setAvatarPath(const QString &username, const QString &filePath) {
    QMutexLocker lock(&m_mutex);
    if (filePath.isEmpty())
        m_paths.remove(username);
    else
        m_paths.insert(username, filePath);
}

QImage AvatarImageProvider::renderCircularAvatar(const QImage &src, int diameter) {
    if (src.isNull() || diameter <= 0)
        return {};

    const int side = std::min(src.width(), src.height());
    const QRect crop((src.width() - side) / 2, (src.height() - side) / 2, side, side);
    const QImage scaled = src.copy(crop).scaled(diameter, diameter, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);

    QImage out(diameter, diameter, QImage::Format_ARGB32_Premultiplied);
    out.fill(Qt::transparent);

    QPainter painter(&out);
    painter.setRenderHint(QPainter::Antialiasing, true);
    painter.setRenderHint(QPainter::SmoothPixmapTransform, true);
    QPainterPath clip;
    clip.addEllipse(0, 0, diameter, diameter);
    painter.setClipPath(clip);
    painter.drawImage(0, 0, scaled);
    painter.end();
    return out;
}

QImage AvatarImageProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize) {
    const QString username = id.section('?', 0, 0);
    QString path;
    {
        QMutexLocker lock(&m_mutex);
        path = m_paths.value(username);
    }

    const int diameter = std::max(64, std::max(requestedSize.width(), requestedSize.height()));
    if (path.isEmpty() || !QFileInfo::exists(path)) {
        if (size)
            *size = QSize();
        return {};
    }

    const QImage src(path);
    const QImage circular = renderCircularAvatar(src, diameter);
    if (size)
        *size = circular.size();
    return circular;
}
