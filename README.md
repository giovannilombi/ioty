# IOTY — Custom Map Poster Studio

**IOTY** is a zero-build, single-file web studio for designing and exporting print-ready **40×50 cm** minimalist map posters powered by real OpenStreetMap vector data.

**Live Demo (GitHub Pages):** [https://giovannilombi.github.io/ioty/](https://giovannilombi.github.io/ioty/)

## Features

- **Fixed design sheet**: the poster is always laid out on the same 40×50 reference sheet; resizing the window only scales the preview, never the composition. Preview and print files share the same drawing code (WYSIWYG).
- **Real cartography**: [MapLibre GL JS](https://maplibre.org/) + [OpenFreeMap](https://openfreemap.org/) vector tiles (OpenStreetMap data), place search via Nominatim, pan/zoom/rotation.
- **108 map presets** in 11 categories (Chiari, Monocromi, Caldi, Vintage, Mare, Verdi, Pastello, Scuri, Metallici, Colorati, plus *I miei*), with search. Each preset also sets the map look (road width, minor roads, buildings, labels coloured with the palette). Every colour and look setting can be changed; edits can be saved into the preset, as a new personal preset, or reverted. Presets sync with the cloud.
- **Texts**: title, optional second line for names (size, italic/normal/caps), coordinates synced from the pin, subtitle; the block recomposes itself when lines are added or removed.
- **Pin**: heart, pin, dot or star with fill colour and optional outline (e.g. white).
- **Poster background & edge**: paper presets (Bianco, Carta, Avorio) or any hex colour; *Passe-partout* or *Margine trasparente*; inner border distance and weight.
- **Smooth bottom fade**: height, solid zone, softness and intensity; computed per pixel with dithering in print files (no banding).
- **IKEA 40×50 frame simulator**: all 17 IKEA.it 40×50 frames with official outer sizes, profile and colours measured from product photos, per-frame lip; 8 wall colours.
- **Scopri (swipe)**: random complete designs with your place, texts and pin; like or skip by dragging, buttons or arrow keys, with undo. Taste learning runs in the browser (Thompson sampling on per-feature like/dislike counts, no AI service): two proposals out of three follow your taste, one is fully random. Filters lock tones, frame families, specific frames, wall, font, margin and fade. Liked designs get their own tab to compare and save as versions.
- **Versions**: save the whole configuration (auto or custom name, date and time), list and delete, compare 2–8 side by side, open a version to see every setting, the exact IKEA frame to buy and its print files.
- **Cloud sync (Supabase)**: sign in with email and password to keep versions, the current configuration and the CMYK profile in sync across browsers and computers. Schema and row-level security in `supabase/schema.sql`.
- **Backup**: download all versions, the current configuration and the CMYK profile as one JSON file and import it in another browser or computer (no duplicates on re-import).
- **Print files**: 300/240/150 DPI, bleed 0/2/3/5 mm; PNG RGB (with DPI metadata), PDF RGB, PDF CMYK via Little CMS with your ICC profile embedded as output intent. The map is re-rendered natively at print resolution.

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
- Vector tiles by [OpenFreeMap](https://openfreemap.org/), rendering by [MapLibre GL JS](https://maplibre.org/)
- Several map themes adapted from [maptoposter](https://github.com/originalankur/maptoposter) (MIT)
- CMYK conversion by [lcms-wasm](https://github.com/mattdesl/lcms-wasm) / Little CMS (MIT)
