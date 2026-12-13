// SPDX-FileCopyrightText: 2021 Carl Schwan <carl@carlschwan.eu>
// SPDX-FileCopyrightText: 2023 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import org.kde.ki18n
import org.kde.kirigami as Kirigami
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.tokodon


// This is the main text content of a status
QQC2.Label {
    id: root

    required property string content
    required property bool expandedPost
    required property bool secondary
    required property bool shouldOpenInternalLinks
    property bool shouldOpenAnyLinks: true
    property bool hoverEnabled: true

    topPadding: 0
    leftPadding: 0
    rightPadding: 0
    bottomPadding: 0
    property string clickedUrl: ""

    Accessible.name: KI18n.i18nc("@info", "Post content")
    Accessible.description: TextHandler.stripHtml(root.content)

    activeFocusOnTab: true
    text: TextHandler.fixBidirectionality(root.content, Config.defaultFont)
    Layout.fillWidth: true
    textFormat: TextEdit.RichText
    wrapMode: TextEdit.Wrap
    color: root.secondary ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.textColor
    onHoveredLinkChanged: if (hoveredLink.length > 0) {
        MainWindow.instance.hoverLinkIndicator.text = hoveredLink;
    } else {
        MainWindow.instance.hoverLinkIndicator.text = "";
    }

    // For desktop
    TapHandler {
        acceptedButtons: Qt.LeftButton
        exclusiveSignals: TapHandler.SingleTap | TapHandler.DoubleTap
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus

        onSingleTapped: eventPoint => {
            const point = root.mapFromGlobal(eventPoint.globalPosition.x, eventPoint.globalPosition.y);
            const foundLink = root.linkAt(point.x, point.y);
            if (foundLink && root.shouldOpenAnyLinks) {
                MainWindow.instance.navigateLink(foundLink, root.shouldOpenInternalLinks);
            }
        }
    }

    QQC2.ContextMenu.onRequested: position => {
        const foundLink = root.linkAt(position.x, position.y);
        // Don't open the menu for internal links because its actions don't apply to them.
        if (!foundLink || foundLink.startsWith("hashtag:/") || foundLink.startsWith("account:/")) {
            return;
        }

        const overlay = root.QQC2.Overlay.overlay;
        const linkMenuComponent = Qt.createComponent("org.kde.tokodon", "LinkMenu");
        const linkMenu = linkMenuComponent.createObject(overlay, {url: foundLink}) as LinkMenu;
        linkMenu?.popup(overlay, root.mapToItem(overlay, position));
    }

    // For mobile
    TapHandler {
        acceptedDevices: PointerDevice.TouchScreen

        onSingleTapped: eventPoint => {
            const point = root.mapFromGlobal(eventPoint.globalPosition.x, eventPoint.globalPosition.y);
            const foundLink = root.linkAt(point.x, point.y);
            if (!foundLink) {
                return;
            }

            if (root.shouldOpenAnyLinks) {
                MainWindow.instance.navigateLink(foundLink, root.shouldOpenInternalLinks)
            }
        }
    }

    HoverHandler {
        enabled: root.hoverEnabled
        cursorShape: root.hoveredLink !== '' ? Qt.PointingHandCursor : Qt.ArrowCursor
    }
}
