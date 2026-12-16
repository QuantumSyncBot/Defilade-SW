# 0003 · Native Spielmechanik als Basis

**Entscheidung:** Wenn eine native Rolle (Fahrzeug, Gebäude, Produktion) passt, nutzt der Mod deren Logik und tauscht nur Modell und Optik. Eigene Logik gibt es nur, wo die Rolle sie verlangt, zum Beispiel beim Lambda-Flug oder einem eigenen Gebäudegrundriss.

**Warum:** Jose will möglichst wenig am Core-Gameplay ändern. Das spart parallele Systeme für Bau, Truppen, Deckung und Wegfindung.

**Verworfen:** eine neue Typ-ID im nativen Produktionskatalog (Demo). `Vehicle.Kind` ist schreibgeschützt, `SupplyNet.train_at()` nahm ID 29 an, lieferte aber ein Standardfahrzeug ohne Flugcontroller. Neu angehen erst, wenn DefiladeSE eine Typregistrierung anbietet.
