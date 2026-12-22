pragma Singleton
import QtQuick

QtObject {
    property var monitors: []
    property var widgetMonitors: []
    property var widgetsMap: ({})
    property int fingerprintState: -1
    property int faceState: -1
}
