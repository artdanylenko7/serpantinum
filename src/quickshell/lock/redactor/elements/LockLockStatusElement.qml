import QtQuick
import "../../../"
import "../../../reusables"
import "../../../widgets/faces/christmas"

Item {
    id: el

    property string variant: "filled"
    property var ctx: null

    readonly property bool plain: el.variant === "plain"
    readonly property string faceState: el.ctx ? el.ctx.lockUI.faceState : "idle"
    readonly property bool faceShown: {
        if (!el.ctx || el.faceState === "idle") return false;
        if (el.faceState === "success") return true;
        let ui = el.ctx.lockUI;
        return !ui.failed && !ui.authenticating && !ui.lockedOut && ui.passwordText === "";
    }
    readonly property bool failed: !!(el.ctx && el.ctx.lockUI.failed) || (el.faceShown && (el.faceState === "failed" || el.faceState === "blocked"))
    readonly property bool christmasRunning: Festive.decorations && el.visible
    readonly property string statusText: {
        if (el.faceShown) return el.ctx.lockUI.faceLabel;
        return el.ctx ? el.ctx.lockUI.statusText : I18n.t("lock.status.locked");
    }

    Loader {
        active: Festive.decorations && !el.plain
        anchors.fill: parent
        z: -1
        sourceComponent: WidgetControlGlow {
            glowColor: el.failed ? Festive.red : Festive.gold
            activeGlow: el.failed
            running: el.christmasRunning
            baseOpacity: 0.34
            spreadX: 12
            spreadY: 10
        }
    }

    ClickButton {
        anchors.fill: parent
        cornerRadius: ThemeBackend.borderRadius
        horizontalPadding: Scaler.s(16)
        buttonIcon: el.faceShown ? "󰱻" : "󰌾"
        iconFontSize: Scaler.s(15)
        buttonText: el.statusText
        textFontSize: Scaler.s(13)
        accentColor: el.plain
            ? "transparent"
            : (Festive.decorations
                ? Qt.tint(Qt.lighter(ThemeBackend.surface0, 1.28), el.failed
                    ? Qt.rgba(Festive.red.r, Festive.red.g, Festive.red.b, 0.28)
                    : Qt.rgba(Festive.red.r, Festive.red.g, Festive.red.b, 0.16))
                : Qt.lighter(ThemeBackend.surface0, 1.28))
        textColor: el.failed ? (Festive.decorations ? Festive.red : ThemeBackend.red) : ThemeBackend.text
        onClicked: if (el.ctx) el.ctx.restoreFocus()
    }

    Loader {
        active: Festive.decorations
        anchors.fill: parent
        z: 10
        sourceComponent: LockPillChristmasDecor {
            plain: el.plain
            cornerRadius: ThemeBackend.borderRadius
            cornerAccent: "star"
            accentOnStart: false
            accentColor: Festive.red
            running: el.christmasRunning
            seed: 839
        }
    }
}
