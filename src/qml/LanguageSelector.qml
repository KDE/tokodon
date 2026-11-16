// SPDX-FileCopyrightText: 2023 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.tokodon
import org.kde.kirigamiaddons.delegates as Delegates
import org.kde.kirigamiaddons.components as Components
import org.kde.kitemmodels

import "Components"

QQC2.Dialog {
    id: controlRoot

    /// The ISO 639 code of the currently selected language, which is highlighted in the list
    property string currentCode

    signal codeSelected(code: string)

    function selectLanguage(code: string): void {
        controlRoot.codeSelected(code);
        controlRoot.close();
    }

    function updateCurrentIndex(): void {
        const row = languageFilterModel.mapFromSource(languageModel.indexOfValue(controlRoot.currentCode)).row;
        // When searching, fall back to the first match so it can be picked with Enter
        if (row === -1 && searchField.text.length > 0 && listView.count > 0) {
            listView.currentIndex = 0;
        } else {
            listView.currentIndex = row;
        }
    }

    parent: MainWindow.instance.overlay
    anchors.centerIn: parent
    modal: true
    focus: true

    title: KI18n.i18nc("@title", "Select Language")

    implicitWidth: Kirigami.Units.gridUnit * 30
    implicitHeight: Kirigami.Units.gridUnit * 30

    padding: 0
    bottomPadding: 1 // HACK: prevent the scrollview to go out of the dialog

    background: Components.DialogRoundedBackground {}

    header: ColumnLayout {
        width: parent.width
        spacing: 0

        RowLayout {
            spacing: 0

            Layout.margins: Kirigami.Units.smallSpacing
            Kirigami.Heading {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                Layout.rightMargin: Kirigami.Units.smallSpacing
                Layout.fillWidth: true
                text: controlRoot.title
            }

            QQC2.ToolButton {
                icon.name: "dialog-close"
                text: KI18n.i18nc("@action:button", "Close")
                display: QQC2.Button.IconOnly
                onClicked: controlRoot.close()
            }
        }

        Kirigami.SearchField {
            id: searchField

            placeholderText: KI18n.i18nc("@info:placeholder", "Search for a language…")
            // Don't take the global search shortcut away from the rest of the application
            focusSequence: ""

            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.largeSpacing
            Layout.rightMargin: Kirigami.Units.largeSpacing
            Layout.bottomMargin: Kirigami.Units.largeSpacing

            onTextChanged: {
                languageFilterModel.filterString = text;
                controlRoot.updateCurrentIndex();
            }
            onAccepted: {
                if (listView.currentItem) {
                    const sourceIndex = languageFilterModel.mapToSource(languageFilterModel.index(listView.currentIndex, 0));
                    controlRoot.selectLanguage(languageModel.getCode(sourceIndex.row));
                }
            }

            Keys.onUpPressed: listView.decrementCurrentIndex()
            Keys.onDownPressed: listView.incrementCurrentIndex()
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }
    }

    footer: null

    onAboutToShow: controlRoot.updateCurrentIndex()
    onOpened: {
        listView.positionViewAtIndex(listView.currentIndex, ListView.Center);
        if (!Kirigami.Settings.isMobile) {
            searchField.forceActiveFocus();
        }
    }

    contentItem: QQC2.ScrollView {
        clip: true

        ListView {
            id: listView

            Kirigami.Theme.colorSet: Kirigami.Theme.View

            currentIndex: -1
            model: KSortFilterProxyModel {
                id: languageFilterModel

                sourceModel: RawLanguageModel {
                    id: languageModel
                }
                filterRoleName: "name"
                filterCaseSensitivity: Qt.CaseInsensitive
            }

            delegate: Delegates.RoundedItemDelegate {
                id: delegate

                required property int index
                required property string name
                required property string code
                required property bool preferred

                highlighted: ListView.isCurrentItem
                text: name
                icon.source: preferred ? "favorite" : undefined

                onClicked: controlRoot.selectLanguage(code)
            }
        }
    }
}
