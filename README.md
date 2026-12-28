# Editable NIIMBOT labels using JSON — no images required

[Русская версия](README.ru.md) · [Examples](examples/) · [Tools](tools/)

A practical, community-developed guide by **HDSupport** to creating fully editable labels in the official NIIMBOT desktop application. You can build equipment labels, asset tags, service stickers and your own layouts without flattening everything into a PNG or modifying the application database.

![Physical test print of the HDSupport V19 server label](docs/printed-v19.webp)

*Physical print of the earlier V19 design. The QR code in this photo was decoded as `SRV-0001`. The downloadable examples use the refined V20 design.*

## 1. What was tested

| Item | Observed result |
| --- | --- |
| Printer | NIIMBOT B1 Pro |
| Application | Official NIIMBOT Windows desktop editor (Flutter-based; exact build not recorded) |
| Label stock | T50*30-230WHITE, 50 × 30 mm, thermal, gap |
| Import | JSON accepted through Open local label, despite the `.jcps` filter |
| Native objects | Text, bold, reverse text, QR codes, horizontal/vertical lines, rounded rectangle |
| Printing | V19 server label printed and QR decoded; V20 accepted by the project owner as the design baseline |

This is an experimentally observed import format, **not an official JCPS specification or a guaranteed public API**. Other printers, label sizes, mobile applications and software builds have not been validated. The twelve V20 files are supplied as examples; individual print and language coverage tests are still needed.

## 2. Quick start

1. Download a JSON file from [`examples/`](examples/), for example [`01_Server.json`](examples/01_Server.json). On GitHub, use the raw/download option, not Save as on the rendered GitHub page.
2. Connect your printer and load the correct label roll.
3. In NIIMBOT, open **Create a label ▾ → Open local label**.
4. In the Windows file dialog, type `*.*` into the **File name** box and press Enter. Select the downloaded `.json` file.
5. If NIIMBOT detects the roll and suggests **T50*30-230WHITE**, choose **Use it** only if this matches the actual stock.
6. Edit text and the QR value by selecting the individual objects. Inspect the preview, save and print one test label.

You do not need to rename the JSON to `.jcps`. No installation directory, database, cloud account or driver modification is required by this procedure.

## 3. Build your own design

Start from a complete working example, not an empty file with only the snippets below. This preserves compatibility fields that the importer may require.

The top-level document uses the following structure (illustrative skeleton):

```json
{
  "labelSize": "400,240",
  "name": "My label",
  "background": "#ffffff",
  "grid": {"show": false, "snap": false, "size": 10},
  "elements": [],
  "batchData": null,
  "batchInput": null,
  "serialSettings": {"start": 1, "step": 1, "pad": 4, "copies": 1},
  "dateSettings": {"format": "M/D/YYYY", "useByDays": 3},
  "zoom": 100,
  "zoomTouched": false
}
```

### Coordinate system — the important part

The tested importer uses **mixed units**. The factor 8 is an import convention, not the physical print DPI. A native clipboard object is not necessarily expressed in the same units as an imported template.

| Property | Observed import convention | Example |
| --- | --- | --- |
| `labelSize` | width and height in units of 8/mm, as a comma-separated string | `"400,240"` = 50 × 30 mm |
| `x`, `y` | millimetres | `3.3`, `6.15` |
| `width`, `height` for text, QR, graph | millimetres × 8 | 10 mm → `80` |
| `fontSize` | imported scale; native clipboard font size × 8 worked in the probe | 2.5 → `20` |
| `width` for `line` | millimetres × 8 | 19 mm → `152` |
| `height` for `line` | millimetres directly | 0.25 mm → `0.25` |
| `lineWidth`, `cornerRadius` for `graph` | native millimetre values retained | `0.3`, `1.5` |

For a different label size, try `width_mm * 8,height_mm * 8` and verify the editor and real roll before printing. For example, `"320,240"` is a candidate for 40 × 30 mm, not a separately validated configuration. Text heights may auto-adjust in the editor.

### Text, bold and reverse printing

Update the following properties in an existing `text` element:

```json
{
  "type": "text",
  "x": 3.3,
  "y": 6.15,
  "width": 344,
  "height": 40.48,
  "value": "ESXI-01",
  "content": "ESXI-01",
  "text": "ESXI-01",
  "textContent": "ESXI-01",
  "fontCode": "ZT001",
  "fontFamily": "ZT001",
  "fontSize": 35.2,
  "fontStyle": ["bold"],
  "colorReverse": 0
}
```

`value` is the key that produced the correct visible text in the tests. Keep the duplicate text properties in the supplied template synchronized. `ZT001` is the observed code for HarmonyOS Sans. Use `fontStyle: []` for normal text; `fontStyle: ["bold"]` for bold. The native clipboard also exposed `underline` and `italic` in that array. For white text on a black background, set `colorReverse: 1` on the text object; no black background image is necessary. The normal, bold, reverse and bold-reverse combinations were verified in the editor using the [text probe](docs/text-style-probe.json).

### Rounded rectangle

The actual object type is `graph`, **not** `rectangle`, `rect`, `shape` or `figure` in the tested importer. These are the geometry and style properties from the V20 frame:

```json
{
  "type": "graph",
  "x": 1.8,
  "y": 1.8,
  "width": 371.2,
  "height": 211.2,
  "graphType": 4,
  "cornerRadius": 1.5,
  "lineType": 1,
  "lineWidth": 0.3,
  "dashwidth": [0.8, 0.8]
}
```

This produces a nominal 46.4 × 26.4 mm frame with rounded corners. Retain the other properties, including the unique `id` and `elementColor: [255,0,0,0]`, from the complete example. The rounded graph was successfully imported after both dimensions were multiplied by 8; native clipboard dimensions alone were too small.

### Horizontal and vertical lines

The `line` object behaves differently. In the [geometry probe](docs/line-geometry-probe.json), horizontal thickness followed `height`, and vertical thickness followed `width / 8`. Changing `strokeWidth`, `lineWidth` or `rotation` alone did not achieve the requested geometry.

| Direction | Example geometry to merge into an existing line |
| --- | --- |
| Horizontal, 19 mm long, 0.25 mm thick | `width: 152, height: 0.25, x1: 0, y1: 0, x2: 152, y2: 0` |
| Vertical, 18 mm long, 0.25 mm thick | `width: 2, height: 18, x1: 0, y1: 0, x2: 0, y2: 18` |

Set `x` and `y` to the desired origin in mm. For clean joins, use matching physical endpoints, accounting for the line thickness. Check the actual printed label; strokes can look different in the preview.

### QR codes

The `qrcode` object in the server example has `width: 76` and `height: 76`, corresponding to a nominal 9.5 × 9.5 mm object. Set `value`, `content`, `text`, and `textContent` to the same payload. Use an asset ID or a short URL, leave a white quiet zone around the modules (at least four modules for ordinary QR codes), and scan a real test print. The visible asset ID and QR payload are independent unless you update both.

## 4. Generate a personal label from the command line

The included Python 3 script uses only the standard library. It clones a complete equipment template, updates the named fields, synchronizes the asset ID and QR code, and writes a new JSON file without modifying the source.

```sh
python tools/customize.py --output my-server.json --name "My server" --hostname LAB-01 --model "My Server Model" --asset-id LAB-0042 --location "R02 / U10" --brand "MyCompany" --website example.com --phone "+1 202 555 0100"
```

Use `--template examples/02_Switch.json` for a switch, or another equipment example. `--header` changes the category. This utility does not automatically resize text; choose short values and review the layout. The output file must not already exist. Import it using section 2. For a completely different design, edit positions and sizes in the JSON or in NIIMBOT.

## 5. Discover native properties yourself (Windows)

This is how the real `fontStyle`, `colorReverse`, `graphType` and `cornerRadius` properties were discovered. NIIMBOT puts selected objects in a custom Windows clipboard format called `com.niimbot.canvas`, containing UTF-8 JSON in the tested build.

1. Create a dummy text object with non-sensitive text, for example `ABC123`.
2. From the repository folder, run the included PowerShell reader:

   ```powershell
   .\tools\read-canvas.ps1 -OutputPath .\normal.json
   ```

3. When prompted, select the object on the NIIMBOT canvas, press Ctrl+C, return to PowerShell and press Enter.
4. Turn on one formatting option, such as Bold, and repeat the script with `styled.json` as the output.
5. Compare the `elements` arrays. Repeat for Reverse type, Figure, or another native object.

The script reads only the named clipboard format; it does not modify the clipboard, application, database or printer. Inspect it before running and follow your organization's PowerShell execution policy. Do not copy real passwords or confidential equipment details. The earlier Windows API extraction was successful; this packaged version has not been run on Windows in the current build environment.

**Clipboard JSON is not identical to an import document.** For example, a native graph with `width: 10, height: 10` needed `width: 80, height: 80` when used in the tested import wrapper. Preserve a known working document and test one property at a time. Do not upload full databases, logs, account settings or share tokens to troubleshoot the format.

## 6. Included templates

| File | Purpose |
| --- | --- |
| `01_Server.json` | Server / hypervisor |
| `02_Switch.json` | Switch |
| `03_Router.json` | Router |
| `04_Firewall.json` | Firewall |
| `05_Storage.json` | Storage / SAN |
| `06_UPS.json` | UPS |
| `07_PatchPanel.json` | Patch panel |
| `08_Universal.json` | General IT device |
| `09_HDSupport_EN.json` | Service sticker — English |
| `10_HDSupport_HY.json` | Service sticker — Armenian |
| `11_HDSupport_RU.json` | Service sticker — Russian |
| `12_Management_Access.json` | Management information; example fields only |

Replace the HDSupport branding and contact details with your own for personal designs. Do not put active administrator passwords on publicly accessible devices or in public repositories. Prefer a password-vault reference. Service stickers have a website QR, while equipment stickers encode the asset ID.

## 7. Troubleshooting and verification

| Symptom | What to check |
| --- | --- |
| JSON file not visible | Type `*.*` in the Windows file chooser; confirm the JSON is extracted from the ZIP. |
| Objects outside the label | Check mixed units: `x/y` in mm, most object dimensions ×8; line height in mm. |
| Double click to edit | Set `value` and synchronize the other text aliases. |
| Tiny frame or QR | Check whether both dimensions need ×8 scaling. |
| Bold or reverse ignored | Use `fontStyle` as an array and numeric `colorReverse`. |
| Solid black bar with no text | Use reverse text rather than overlaying black text on a black line. |
| Glyph missing | Try a supported font or simpler characters; Armenian and emoji coverage is not universal. |
| QR does not scan | Shorten the payload, increase QR size or quiet zone, adjust print quality, test again. |
| Broken horizontal print marks | Inspect the label and follow the manufacturer's head-cleaning and maintenance instructions; the cause is not established from a photo alone. |

When reporting a result, include the application version, printer model, label size, test JSON without sensitive data, screenshot and (if possible) a photo of the print. Contributions that document new object types and verified units are welcome.

## About

Developed and tested during HDSupport's IT label design experiments in December 2026. Independent community documentation; not affiliated with or endorsed by NIIMBOT. NIIMBOT is the respective owner's trademark. No vendor binaries, fonts or private databases are included. A redistribution license has not been selected; the repository owner should choose one before public release.
