// SPDX-FileCopyrightText: 2023 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QAbstractListModel>
#include <QQmlEngine>

/**
 * @brief Model of the languages a post can be written in.
 *
 * The user's preferred languages are listed first, followed by the others in alphabetical order of their name.
 */
class RawLanguageModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum CustomRoles { NameRole = Qt::UserRole + 1, CodeRole, PreferredRole };

    explicit RawLanguageModel(QObject *parent = nullptr);

    [[nodiscard]] QVariant data(const QModelIndex &index, int role) const override;
    [[nodiscard]] int rowCount(const QModelIndex &parent) const override;
    [[nodiscard]] QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE [[nodiscard]] QString getCode(int index) const;
    Q_INVOKABLE QModelIndex indexOfValue(const QString &code);

private:
    struct Language {
        QString name;
        QString iso639code;
        bool preferred = false;
    };

    QList<Language> m_languages;
};
