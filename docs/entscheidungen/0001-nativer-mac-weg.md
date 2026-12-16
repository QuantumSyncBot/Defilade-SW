# 0001 · DefiladeSE nativ per dylib, keine App-Kopie (16.12.2026)

**Entscheidung:** Für Early Access wird DefiladeSE 1.1.3 macOS (sirsmoustache, Nexus mods/3) über `libsentry.macos.release.dylib` in `Frameworks/` geladen.

**Verworfen:** der eigene Starter aus der Demo-Zeit (App-Kopie `Defilade-Mods.app`, `project.binary`, `mod_start/boot.gd`). Er funktionierte, war aber ein zweiter Stand mit eigenen Anpassungen. Jose hielt ihn für unnötig. Er liegt in `archive/demo/mac-starter/` als Rückfall.

**Folge:** Nach jedem Steam-Update muss die dylib neu eingesetzt werden. Der Render-Fix läuft über die Steam-Startoption statt über einen Neustart-Trick.
