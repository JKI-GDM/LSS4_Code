# LSS4 Bodenerosion – Code & Hilfestellung

Materialien zur Übung **Bodenerosion** (Land System Science 4): Hilfestellung-Skript, Beispieldaten für das Untersuchungsgebiet Könnern und die zugehörige Dokumentation.

Berechnet wird der potenzielle Bodenabtrag durch Wasser nach der **ABAG (DIN 19708)**

```         
A = R · K · LS        [t / (ha · a)]
```

Im Mittelpunkt steht die **Sensitivität gegenüber den Eingangsdaten** in einem 2×2-Design: K aus zwei Bodenquellen (VBK50 vs. Bodenschätzung) × LS in zwei Varianten (freie Hanglänge vs. Feldblock-Begrenzung). Das Skript zeigt zwei Bausteine: die **Kopplung von R und SAGA-GIS** (LS-Faktor) und **Machine Learning** (Random Forest) zur **Variable Importance** der Faktoren.

## Inhalt

| Datei / Ordner | Beschreibung |
|------------------------------------|------------------------------------|
| `Helper.R` | Hilfestellung-Skript (ein Einstiegspunkt). **Kein** fertiger Abgabe-Code. |
| `INPUT/` | Eingangsdaten für Könnern (Geodaten – **nur Kursnutzung**, siehe Lizenz). |
| `OUTPUT/` | Ergebnisse des Skriptlaufs (wird automatisch angelegt). |
| `2026_Aufgabenstellung_LSS4_Bodenerosion.pdf` | Aufgabenstellung der Übung. |
| `2026_GUIDELINE_FDM_CodePublishing_Codeberg.pdf` | Leitfaden zur FAIRen Code-Publikation (Git/Codeberg/Zenodo). |
| `LSS4_Code.Rproj` | RStudio-Projekt (relative Pfade). |

## Voraussetzungen

- **R** (≥ 4.x) und **RStudio**.
- **SAGA-GIS** mit Kommandozeilen-Programm `saga_cmd` (Version notieren, z. B. 9.5.0).
- R-Pakete (werden von `Helper.R` bei Bedarf installiert): `terra`, `sf`, `Rsagacmd`, `caret`, `ranger`, `corrplot`.

## Ausführung (ein Einstiegspunkt)

1.  `LSS4_Code.Rproj` in RStudio öffnen (sorgt für relative Pfade).
2.  In `Helper.R` nur den **Einstellungs-Block** anpassen – insbesondere den Pfad `SAGA.BIN` zur SAGA-Programmdatei `saga_cmd`.
3.  `Helper.R` ausführen. Ergebnisse landen in `OUTPUT/`.

## Eingangsdaten (`INPUT/`)

| Datei | Inhalt | Quelle |
|------------------------|------------------------|------------------------|
| `DGM90_EPSG31468.asc` (auch 20/40 m) | Digitales Geländemodell | ⟨Quelle/DOI ergänzen⟩ |
| `Koennern_VBK_EPSG31468.shp` | K-Faktor aus VBK50 (Spalte `K_Faktor`) | ⟨Quelle/Lizenz ergänzen⟩ |
| `Koennern_BS_EPSG31468.shp` | K-Faktor aus Bodenschätzung (Spalte `KBxKH_BSGB`) | ⟨Quelle/Lizenz ergänzen⟩ |
| `Koennern_Feldblock_EPSG31468.shp` | Feldblöcke / Schlaggrenzen (LPIS/InVeKoS) | ⟨Quelle/Lizenz ergänzen⟩ |
| `R-Faktor_EPSG31468.tif` | Regenerosivität (DWD/RADKLIM) | Auerswald et al. (2019), <https://doi.org/10.5194/hess-23-1819-2019> |

Alle Layer liegen in EPSG:31468 (Gauß-Krüger Zone 4) vor. Details siehe `INPUT/readme.md`.

> **Hinweis:** Die Eingangsdaten sind **nur für die Lehrveranstaltung** nutzbar und dürfen **nicht weiterverbreitet** werden (siehe Abschnitt *Lizenz*). Vor jeder öffentlichen Veröffentlichung (z. B. Codeberg/Zenodo) ist der Ordner `INPUT/` auszuschließen (`.gitignore`).

## Ergebnisse (`OUTPUT/`)

- Vier A-Raster: `A_KVBK_LSfree.tif`, `A_KVBK_LSfb.tif`, `A_KBS_LSfree.tif`, `A_KBS_LSfb.tif`.
- Kennzahlentabelle: `summary_stats.csv`.
- Differenzkarten sowie Korrelations- und Variable-Importance-Auswertung (im Skript).

## Lizenz

Code, Dokumentation und Daten sind **getrennt** lizenziert:

| Bestandteil | Lizenz / Status |
|------------------------------------|------------------------------------|
| **Code** (`Helper.R`) | MIT License |
| **Dokumentation & Ergebnisse** (README, Aufgabenstellung, Plots, Interpretation) | CC BY 4.0 |
| **Eingangsdaten** (`INPUT/`) | **Keine offene Lizenz** – ausschließlich Kursnutzung, keine Weiterverbreitung; es gelten die Bedingungen der jeweiligen Datengeber. |

Hintergrund: Die Geodaten (insb. Bodenschätzung, Feldblöcke/InVeKoS, DGM) unterliegen den Nutzungsbedingungen der ursprünglichen Anbieter und können nicht unter eine offene Lizenz gestellt werden. Eine Creative-Commons-Lizenz ist hier **nicht** geeignet, da alle CC-Lizenzen die Weiterverbreitung erlauben.

## Zitation

Möller, M. (2026): *LSS4 Bodenerosion – Code & Hilfestellung* (v1.0). Julius Kühn-Institut (JKI). Eine `CITATION.cff` kann ergänzt werden.

## Kontakt

Markus Möller · Julius Kühn-Institut (JKI), Forschungsdatenmanagement · [markus.moeller\@julius-kuehn.de](mailto:markus.moeller@julius-kuehn.de){.email}
