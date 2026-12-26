pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property string fontFamily: "Google Sans Flex"
    readonly property bool isLight: background.hslLightness > 0.5

    // Default palette (fallback if colors.json is missing)
    property color background: "#111418"
    property color error: "#ffb4ab"
    property color error_container: "#93000a"
    property color inverse_on_surface: "#2e3135"
    property color inverse_primary: "#37618e"
    property color inverse_surface: "#e1e2e8"
    property color on_background: "#e1e2e8"
    property color on_error: "#690005"
    property color on_error_container: "#ffdad6"
    property color on_primary: "#003259"
    property color on_primary_container: "#d2e4ff"
    property color on_primary_fixed: "#001c37"
    property color on_primary_fixed_variant: "#1b4975"
    property color on_secondary: "#253141"
    property color on_secondary_container: "#d7e3f8"
    property color on_secondary_fixed: "#101c2b"
    property color on_secondary_fixed_variant: "#3c4858"
    property color on_surface: "#e1e2e8"
    property color on_surface_variant: "#c3c6cf"
    property color on_tertiary: "#3b2947"
    property color on_tertiary_container: "#f3daff"
    property color on_tertiary_fixed: "#251431"
    property color on_tertiary_fixed_variant: "#533f5f"
    property color outline: "#8d9199"
    property color outline_variant: "#43474e"
    property color primary: "#a1c9fd"
    property color primary_container: "#1b4975"
    property color primary_fixed: "#d2e4ff"
    property color primary_fixed_dim: "#a1c9fd"
    property color scrim: "#000000"
    property color secondary: "#bbc7db"
    property color secondary_container: "#3c4858"
    property color secondary_fixed: "#d7e3f8"
    property color secondary_fixed_dim: "#bbc7db"
    property color shadow: "#000000"
    property color surface: "#111418"
    property color surface_bright: "#36393e"
    property color surface_container: "#1d2024"
    property color surface_container_high: "#272a2f"
    property color surface_container_highest: "#32353a"
    property color surface_container_low: "#191c20"
    property color surface_container_lowest: "#0b0e13"
    property color surface_dim: "#111418"
    property color surface_tint: "#a1c9fd"
    property color surface_variant: "#43474e"
    property color tertiary: "#d7bde4"
    property color tertiary_container: "#533f5f"
    property color tertiary_fixed: "#f3daff"
    property color tertiary_fixed_dim: "#d7bde4"

    property var colorsFile: FileView {
        path: Quickshell.env("HOME") + "/.local/state/quickshell/user/generated/colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const output = text().trim()
            if (output === "")
                return
            try {
                const newColors = JSON.parse(output)
                for (const key in newColors) {
                    if (root.hasOwnProperty(key) && key !== "objectName") {
                        root[key] = newColors[key]
                    }
                }
            } catch (e) {
                console.log("Failed to parse end4 colors.json:", e)
            }
        }
    }
}
