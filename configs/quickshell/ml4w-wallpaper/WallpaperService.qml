pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Reads the ML4W wallpaper folder and end4's current wallpaper/switchwall script
// so picking a wallpaper in the ML4W carousel updates both end4's wallpaper and
// matugen theme seamlessly.
Singleton {
    id: root

    property string defaultWallpaperFolder: Quickshell.env("HOME") + "/.config/ml4w/wallpapers"
    property string wallpaperSettingFile: Quickshell.env("HOME") + "/.config/ml4w/settings/wallpaper-folder"
    property string end4ConfigFile: Quickshell.env("HOME") + "/.config/illogical-impulse/config.json"
    property string switchwallScript: Quickshell.env("HOME") + "/.config/quickshell/ii/scripts/colors/switchwall.sh"

    property string wallpaperFolder: defaultWallpaperFolder
    property string wallpaperFolderSetting: ""
    property string currentWallpaper: ""

    FileView {
        id: wallpaperDirSettingFileHandler
        path: Qt.url(root.wallpaperSettingFile)
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.updateWallpaperFolder(text().trim())
        onLoadFailed: root.wallpaperFolder = root.defaultWallpaperFolder
    }

    FileView {
        id: end4ConfigFileHandler
        path: Qt.url(root.end4ConfigFile)
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const cfg = JSON.parse(text())
                root.currentWallpaper = (cfg && cfg.background && cfg.background.wallpaperPath) ? cfg.background.wallpaperPath : ""
            } catch (e) {
                console.log("Failed to parse end4 config.json:", e)
            }
        }
    }

    function updateWallpaperFolder(dirString): void {
        if (!dirString) {
            root.wallpaperFolderSetting = ""
            root.wallpaperFolder = root.defaultWallpaperFolder
            return
        }
        root.wallpaperFolderSetting = dirString
        root.wallpaperFolder = dirString.replace(/~|\$HOME/g, Quickshell.env("HOME"))
    }

    function isCurrent(fileName): bool {
        if (root.currentWallpaper === "" || fileName === "")
            return false
        const current = root.currentWallpaper.substring(root.currentWallpaper.lastIndexOf("/") + 1)
        return current === fileName || current.endsWith("-" + fileName)
    }

    function apply(filePath): void {
        if (!filePath || filePath.length === 0)
            return
        Quickshell.execDetached([root.switchwallScript, "--image", filePath])
    }
}
