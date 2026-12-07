import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets
import qs.Commons
import qs.Widgets
import qs.Services.UI

Item {
    id: root

    property var pluginApi: null

    readonly property var geometryPlaceholder: panelContainer
    readonly property bool allowAttach: true

    property real contentPreferredWidth: 400 * Style.uiScaleRatio
    property real contentPreferredHeight: panelContainerLayout.implicitHeight * Style.uiScaleRatio + Style.marginM * 2

    property var editPowerLimit: pluginApi?.mainInstance?.gpus.map(gpu => gpu.powerLimitCurrent)

    // Shared column width reference (content area minus outer margins, table inner margins, and column spacing)
    // readonly property real tableContentWidth: panelContainer.width - 2 * Style.marginL - 2 * Style.marginS - 2 * Style.marginS - 2 * Style.marginM

    // Component.onCompleted: {
    // }

    Rectangle {
        id: panelContainer
        anchors.fill: parent
        color: "transparent"

        ColumnLayout {
            id: panelContainerLayout
            anchors {
                fill: parent
                margins: Style.marginL
            }
            spacing: Style.marginL

            NBox {
                // id: title
                Layout.fillWidth: true
                Layout.preferredHeight: titleLayout.implicitHeight + Style.marginM * 2

                RowLayout {
                    id: titleLayout
                    anchors.fill: parent
                    anchors.margins: Style.marginM
                    spacing: Style.marginS

                    NIcon {
                        // icon: "arrow-big-down-lines"
                        icon: "cpu-2"
                        color: Color.mPrimary
                        pointSize: Style.fontSizeXL
                    }

                    NText {
                        Layout.fillWidth: true
                        text: pluginApi?.tr("panel.title")
                        font.weight: Style.fontWeightBold
                        pointSize: Style.fontSizeXL
                        color: Color.mOnSurface
                    }

                    NIconButton {
                        icon: "close"
                        baseSize: Style.baseWidgetSize * 0.8
                        onClicked: pluginApi.closePanel(pluginApi.panelOpenScreen)
                    }
                }
            }

            // NBox {
            //     Layout.fillWidth: true
            //     Layout.preferredHeight: dataLayout.implicitHeight + Style.marginM * 2

            //     RowLayout {
            //         id: dataLayout
            //         anchors.fill: parent
            //         anchors.margins: Style.marginM
            //         spacing: Style.marginS

            //         NText {
            //             Layout.fillWidth: true
            //             // text: pluginApi?.tr("panel.title")
            //             text: `${}`
            //             font.weight: Style.fontWeightBold
            //             pointSize: Style.fontSizeXL
            //             color: Color.mOnSurface
            //         }

            //         NIconButton {
            //             icon: "close"
            //             baseSize: Style.baseWidgetSize * 0.8
            //             onClicked: pluginApi.closePanel(pluginApi.panelOpenScreen)
            //         }
            //     }
            // }

            ColumnLayout {
                // id: repeaterLayout
                Layout.fillHeight: true
                Repeater {
                    model: pluginApi?.mainInstance?.gpus
                    NBox {
                        required property var modelData
                        property int editPowerLimit: root.editPowerLimit[modelData.index]
                        Layout.fillWidth: true
                        Layout.preferredHeight: lol.implicitHeight + 2 * Style.marginM

                        ColumnLayout {
                            id: lol
                            anchors.fill: parent
                            anchors.margins: Style.marginM
                            spacing: Style.marginL
                            RowLayout {
                                Layout.fillWidth: true
                                NText {
                                    text: `[${modelData.index}]`
                                    color: Color.mPrimary
                                }
                                NLabel {
                                    label: modelData.name
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                NText {
                                    text: pluginApi?.tr("panel.driver")
                                    color: Color.mOnSurface
                                    pointSize: Style.fontSizeXS
                                }
                                NText {
                                    text: modelData.driverVersion
                                    color: Color.mPrimary
                                    pointSize: Style.fontSizeXS
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Style.marginL
                                uniformCellSizes: true
                                RowLayout {
                                    Layout.fillWidth: true
                                    NIcon {
                                        icon: "cpu-2"
                                        color: Color.mPrimary
                                        pointSize: Style.fontSizeM
                                    }
                                    NText {
                                        // Layout.fillWidth: true
                                        text: `${modelData.gpuUtilization} %`
                                        color: Color.mPrimary
                                        pointSize: Style.fontSizeXS
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    NIcon {
                                        icon: "flame"
                                        color: Color.mPrimary
                                        pointSize: Style.fontSizeM
                                    }
                                    NText {
                                        // Layout.fillWidth: true
                                        text: `${modelData.powerDraw} / ${modelData.powerLimitCurrent} W`
                                        color: Color.mPrimary
                                        pointSize: Style.fontSizeXS
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    NIcon {
                                        icon: "temperature"
                                        color: Color.mPrimary
                                        pointSize: Style.fontSizeM
                                    }
                                    NText {
                                        // Layout.fillWidth: true
                                        text: `${modelData.gpuTemperature} C`
                                        color: Color.mPrimary
                                        pointSize: Style.fontSizeXS
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Style.marginL
                                NSlider {
                                    Layout.fillWidth: true
                                    from: modelData.powerLimitMin
                                    to: modelData.powerLimitMax
                                    stepSize: 1
                                    value: editPowerLimit
                                    onValueChanged: {
                                        editPowerLimit = value;
                                        root.editPowerLimit[modelData.index] = value;
                                    }
                                }
                                NText {
                                    text: `${editPowerLimit} W`
                                    color: Color.mPrimary
                                }
                            }
                        }
                    }
                }
            }

            // Footer
            NBox {
                // id: footer
                Layout.fillWidth: true
                Layout.preferredHeight: footerLayout.implicitHeight + 2 * Style.marginM

                ColumnLayout {
                    id: footerLayout
                    anchors.fill: parent
                    anchors.margins: Style.marginM
                    spacing: Style.marginL

                    RowLayout {
                        spacing: Style.marginS
                        NButton {
                            Layout.fillWidth: true
                            text: pluginApi?.tr("panel.apply")
                            onClicked: {
                                for (let i = 0; i < root.editPowerLimit.length; i++)
                                    pluginApi.mainInstance.setPowerLimit.run(i, root.editPowerLimit[i]);
                            }
                        }
                        // NButton {
                        //     Layout.fillWidth: true
                        //     text: pluginApi?.tr("panel.cancel")
                        //     onClicked: {
                        //         Logger.d("Arch Updater", "Updating from panel...");
                        //         root.pluginApi.mainInstance.update();
                        //         pluginApi.closePanel(pluginApi.panelOpenScreen);
                        //     }
                        // }
                        // NIconButton {
                        //     icon: "settings"
                        //     onClicked: {
                        //         Logger.d("Arch Updater", "Opening settings from panel...");
                        //         BarService.openPluginSettings(pluginApi.panelOpenScreen, pluginApi.manifest);
                        //         if (pluginApi.pluginSettings.closeOnSettings ?? pluginApi.manifest.metadata.closeOnSettings.boldVerPanel) {
                        //             pluginApi.closePanel(pluginApi.panelOpenScreen);
                        //         }
                        //     }
                        // }
                    }
                }
            }
        }
    }
}
