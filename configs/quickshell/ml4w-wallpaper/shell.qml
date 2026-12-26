//@ pragma UseQApplication

import Quickshell
import QtQuick

ShellRoot {
    WallpaperCarousel {
        id: carousel
    }

    Component.onCompleted: {
        if (Quickshell.env("ML4W_WALLPAPER_OPEN_ON_START") === "1") {
            Qt.callLater(() => carousel.open())
        }
    }
}
