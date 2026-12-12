# dmgbuild settings: .DS_Store is written programmatically, without Finder —
# the layout is guaranteed to land in the image (the AppleScript path lost it).
import os.path

app = defines.get("app", "dist/Hop.app")  # noqa: F821

format = defines.get("format", "UDZO")  # noqa: F821
# Sized from the bundle: a fixed size silently truncated the copy once Hop outgrew it.
app_bytes = sum(os.path.getsize(os.path.join(root, name))
                for root, _, names in os.walk(app) for name in names
                if not os.path.islink(os.path.join(root, name)))
size = f"{app_bytes * 13 // 10 // 1_000_000 + 20}M"
files = [app]
symlinks = {"Applications": "/Applications"}

icon = "assets/AppIcon.icns"  # volume icon

background = "dist/dmg-bg.png"
window_rect = ((200, 160), (640, 400))
default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False

icon_size = 128
text_size = 13
# SPEC: the row sits high enough to leave the caption room above Finder's status
# bar; make-dmg-bg.swift draws the arrow and the label pads from the same value.
icon_locations = {
    os.path.basename(app): (170, 165),
    "Applications": (470, 165),
}
