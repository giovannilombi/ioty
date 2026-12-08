# IOTY — Custom Map Poster Studio

**IOTY** is a zero-build, single-file web studio for designing and exporting print-ready **40×50 cm** minimalist map posters powered by real OpenStreetMap vector data.

**Live Demo (GitHub Pages):** [https://giovannilombi.github.io/ioty/](https://giovannilombi.github.io/ioty/)

## Features

- **100% Real Cartography**: Built with [MapLibre GL JS](https://maplibre.org/) and [OpenFreeMap](https://openfreemap.org/) vector tiles (OpenStreetMap data). Search any place worldwide via Nominatim or fine-tune pan, zoom, and rotation manually.
- **Full Style Customization**:
  - 5 one-click color presets (Cream, Night, Minimal, Sand, Sage)
  - Custom color pickers for land, water, buildings, parks, major roads, and minor roads
  - Adjustable road widths and optional map labels toggle
- **Typography & Marker Controls**:
  - Custom title, coordinates (with 1-click DMS sync from pin position), and subtitle
  - Curated print fonts (*Montserrat*, *Playfair Display*, *Cormorant Garamond*, *Inter*)
  - Click-to-place custom markers (Heart, Pin, Dot, Star)
- **Poster background & edge mode**:
  - Paper presets (Bianco, Carta, Avorio) or any custom colour via picker or hex input
  - *Passe-partout* (plain paper outside the inner border) or *Margine trasparente* (map bleeds to the edge)
- **IKEA 40×50 cm Frame Simulator**:
  - All 17 IKEA.it 40×50 frames (FISKBO, KNOPPÄNG, HÄCKHAGTORN, LOMVIKEN, RÖDALM, SILVERHÖJDEN, KLOTKÖRSBÄR, EDSBRUK) with prices and links
  - Outer size from IKEA's official measurements; front profile width and colour profile measured from each 40×50 product photo
  - Per-frame lip over the print (from ~0.25 cm on LOMVIKEN to ~1 cm on RÖDALM), reflected in the safety guide and margin calculator
- **Print-Ready Export**:
  - **PNG 300 DPI** (`4724 × 5906 px`)
  - **PDF 400 × 500 mm** via [jsPDF](https://github.com/parallax/jsPDF)
  - Automatically excludes UI guides and frame mockups for clean lab printing

## Quick Start

No build step or dependencies required.

1. Clone the repository:
   ```bash
   git clone https://github.com/giovannilombi/ioty.git
   cd ioty
   ```
2. Open `index.html` in your browser — or serve the folder locally:
   ```bash
   python3 -m http.server 8000
   ```
   then visit http://localhost:8000.

## Credits

- Map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors
- Vector tiles by [OpenFreeMap](https://openfreemap.org/)
- Rendering by [MapLibre GL JS](https://maplibre.org/), PDF export by [jsPDF](https://github.com/parallax/jsPDF)
