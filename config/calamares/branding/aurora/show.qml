import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation

    Timer {
        interval: 6000
        running: true
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Rectangle { anchors.fill: parent; color: "#0E1328" }
        Text {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            color: "#FFFFFF"
            font.pixelSize: 28
            text: "Instalando AarónOS 1.0 Aurora\n\nEscritorio KDE Plasma en español"
        }
    }

    Slide {
        Rectangle { anchors.fill: parent; color: "#0E1328" }
        Text {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            color: "#40E0A0"
            font.pixelSize: 26
            text: "Falkon, Dolphin, Konsole, VLC y más\nya vienen incluidos."
        }
    }
}
