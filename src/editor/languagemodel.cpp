// SPDX-FileCopyrightText: 2023 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "editor/languagemodel.h"

#include <KLocalizedString>
#include <QCollator>

using namespace Qt::Literals::StringLiterals;

namespace
{
QString languageName(const QLocale::Language language, const QString &code)
{
    // Use the native language name if it exists
    if (const QString nativeName = QLocale(language).nativeLanguageName(); !nativeName.isEmpty()) {
        return i18nc("@info:label %1 is the native language name, and %2 is the localized name. For example, 'dansk (Danish)'",
                     "%1 (%2)",
                     nativeName,
                     QLocale::languageToString(language));
    } else if (const QString languageString = QLocale::languageToString(language); !languageString.isEmpty()) {
        return languageString;
    } else {
        return code;
    }
}
}

RawLanguageModel::RawLanguageModel(QObject *parent)
    : QAbstractListModel(parent)
{
    QStringList preferredLanguages;
    for (const auto &language : QLocale().uiLanguages()) {
        if (!language.contains('-'_L1)) {
            preferredLanguages.push_back(language);
        }
    }

    QList<QLocale::Language> seenLanguages;
    const auto locales = QLocale::matchingLocales(QLocale::AnyLanguage, QLocale::AnyScript, QLocale::AnyCountry);
    for (const auto &locale : locales) {
        const auto language = locale.language();
        if (seenLanguages.contains(language) || language == QLocale::C) {
            continue;
        }
        seenLanguages.push_back(language);

        const QString code = QLocale::languageToCode(language, QLocale::ISO639);
        m_languages.push_back({
            .name = languageName(language, code),
            .iso639code = code,
            .preferred = preferredLanguages.contains(code),
        });
    }

    QCollator collator;
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::ranges::stable_sort(m_languages, [&collator](const Language &left, const Language &right) {
        if (left.preferred != right.preferred) {
            return left.preferred;
        }
        return collator.compare(left.name, right.name) < 0;
    });
}

QVariant RawLanguageModel::data(const QModelIndex &index, int role) const
{
    if (!checkIndex(index, QAbstractItemModel::CheckIndexOption::IndexIsValid)) {
        return {};
    }

    const auto &language = m_languages[index.row()];
    switch (role) {
    case CustomRoles::NameRole:
        return language.name;
    case CustomRoles::CodeRole:
        return language.iso639code;
    case CustomRoles::PreferredRole:
        return language.preferred;
    default:
        return {};
    }
}

int RawLanguageModel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent);

    return m_languages.count();
}

QHash<int, QByteArray> RawLanguageModel::roleNames() const
{
    return {{CustomRoles::NameRole, "name"}, {CustomRoles::CodeRole, "code"}, {CustomRoles::PreferredRole, "preferred"}};
}

QString RawLanguageModel::getCode(const int index) const
{
    return m_languages[index].iso639code;
}

QModelIndex RawLanguageModel::indexOfValue(const QString &code)
{
    const auto it = std::ranges::find(std::as_const(m_languages), code, &Language::iso639code);
    if (it != m_languages.cend()) {
        return index(std::distance(m_languages.cbegin(), it), 0);
    } else {
        return {};
    }
}

#include "moc_languagemodel.cpp"
