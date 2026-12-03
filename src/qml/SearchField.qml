// SPDX-FileCopyrightText: 2021 Jonah Brüchert <jbb@kaidan.im>
// SPDX-FileCopyrightText: 2023 Mathis Brüchert <mbb@kaidan.im>
// SPDX-FileCopyrightText: 2023 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.tokodon

/**
 * SearchField with a Popup to show autocompletion entries or search results
 */
Controls.SearchField {
    id: root

    Accessible.name: KI18n.i18nc("@info:label", "Search")
    Accessible.searchEdit: true

    onTextEdited: searchDelay.restart()

    onTextChanged: if (text.length === 0) {
        searchDelay.stop();
        popup?.close();
    }

    onAccepted: {
        searchDelay.stop();
        if (text.trim().length > 0) {
            Navigation.searchFor(text);
        }
    }
    onSearchButtonPressed: {
        popup?.close();
        accepted();
    }

    onVisibleChanged: if (!visible) {
        searchDelay.stop();
        popup?.close();
    }

    Timer {
        id: searchDelay
        interval: Kirigami.Units.humanMoment
        onTriggered: if (root.activeFocus && root.text.trim().length > 2) {
            searchPopup.model.search(root.text);
            root.popup?.open();
        }
    }

    popup.background: Kirigami.ShadowedRectangle {
        Kirigami.Theme.colorSet: Kirigami.Theme.View
        Kirigami.Theme.inherit: false

        color: Kirigami.Theme.backgroundColor
        radius: Kirigami.Units.cornerRadius
        border.width: 1
        border.color: Kirigami.ColorUtils.linearInterpolation(color, Kirigami.Theme.textColor, Kirigami.Theme.frameContrast)
        shadow.size: 8
        shadow.yOffset: 2
        shadow.color: Qt.rgba(0, 0, 0, 0.3)
    }

    popup.contentItem: SearchView {
        id: searchPopup
        implicitHeight: Kirigami.Units.gridUnit * 20
        text: root.text
        onItemSelected: {
            searchDelay.stop();
            root.popup.close();
        }
    }
}
