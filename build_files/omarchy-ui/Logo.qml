import QtQuick
import QtQuick.Shapes

// Valhalla: replaces Omarchy's wordmark (default/splash/ui/Logo.qml) in the
// startup cover after login. The Yggdrasil logo (system_files/usr/share/
// valhalla/branding/valhalla-logo.svg, 200x200 viewBox, strokes only),
// centred in the box the caller gives, in the colour it sets (the theme's
// accent). Same interface as Omarchy's: a `color` property, 810x190 default.
Item {
  id: logo

  property color color

  width: 810
  height: 190

  // Logo side in pixels and the scale from the 200-unit drawing
  readonly property real side: Math.min(width, height)
  readonly property real k: side / 200

  Shape {
    x: (logo.width - logo.side) / 2
    y: (logo.height - logo.side) / 2
    width: logo.side
    height: logo.side
    preferredRendererType: Shape.CurveRenderer

    // Ring
    ShapePath {
      strokeColor: logo.color
      strokeWidth: 2.5 * logo.k
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      scale: Qt.size(logo.k, logo.k)
      PathSvg { path: "M12 100a88 88 0 1 0 176 0a88 88 0 1 0 -176 0Z" }
    }
    // Trunk
    ShapePath {
      strokeColor: logo.color
      strokeWidth: 6 * logo.k
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      scale: Qt.size(logo.k, logo.k)
      PathSvg { path: "M100 170V30" }
    }
    // Branches and roots
    ShapePath {
      strokeColor: logo.color
      strokeWidth: 4 * logo.k
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      scale: Qt.size(logo.k, logo.k)
      PathSvg {
        path: "M100 112C100 87.5 120.8 68.8 159.4 62.9 M100 112C100 87.5 79.2 68.8 40.6 62.9 "
            + "M100 98C100 63.6 113 47.5 137.1 40.6 M100 98C100 63.6 87 47.5 62.9 40.6 "
            + "M100 124C100 137.3 115.7 150.1 145 153.6 M100 124C100 137.3 84.3 150.1 55 153.6 "
            + "M100 136C100 151.6 106.8 163.5 119.3 167.3 M100 136C100 151.6 93.2 163.5 80.7 167.3"
      }
    }
  }
}
