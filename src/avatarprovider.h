#pragma once

// Ported from thegoodkhiid/omarchy-settings (4ea9793), MIT License,
// Copyright (c) 2026 TumiAndrew.

#include <QHash>
#include <QImage>
#include <QMutex>
#include <QQuickImageProvider>
#include <QString>

// Renders circular-clipped user profile avatars for `image://avatar/<user>?v=N`.
// Uses QPainter clipping so avatars look crisp on both GPU and offscreen software
// rendering without extra Qt shader dependencies.
class AvatarImageProvider : public QQuickImageProvider {
public:
    AvatarImageProvider();

    void setAvatarPath(const QString &username, const QString &filePath);
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;

    static QImage renderCircularAvatar(const QImage &src, int diameter);

private:
    QMutex m_mutex;
    QHash<QString, QString> m_paths;
};
