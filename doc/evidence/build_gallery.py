"""Build a self-contained LD-004R visual review HTML file.

Reads still PNGs and animation frame folders produced by the macOS example
capture, writes GIFs, and embeds both in one HTML file. Browser captures from
the LD-004R pass are embedded from ld004r/ when those files are present.
"""

import base64
import html
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent
REVIEW = ROOT / "review"
OUT = ROOT / "ld-004r-visual-review.html"
BROWSER = ROOT / "ld004r"

STILLS = [
    (
        "01-expanded-glass-light.png",
        "Expanded glass dock — light",
        "1280×800. Glass, light theme, three destinations, no accessories, controls hidden. Example blur 28, radius 28.",
    ),
    (
        "02-expanded-glass-dark.png",
        "Expanded glass dock — dark",
        "1280×800. Glass, dark theme, three destinations, no accessories, controls hidden.",
    ),
    (
        "03-collapsed-glass.png",
        "Collapsed glass dock",
        "1280×800. Glass, dark theme, collapsed cluster, three destinations, no accessories.",
    ),
    (
        "04-plain-light.png",
        "Plain navigation — light",
        "1280×800. Plain renderer, light theme, three destinations, no accessories.",
    ),
    (
        "05-plain-dark.png",
        "Plain navigation — dark",
        "1280×800. Plain renderer, dark theme, three destinations, no accessories.",
    ),
    (
        "06-trailing-only.png",
        "Trailing accessory only",
        "1280×800. Glass, dark theme, compact trailing Action slot, no top accessory.",
    ),
    (
        "07-top-only.png",
        "Top accessory only",
        "1280×800. Glass, dark theme, top accessory, no trailing slot.",
    ),
    (
        "08-both-accessories.png",
        "Both accessories",
        "1280×800. Glass, dark theme, top accessory and compact trailing slot together.",
    ),
    (
        "09-expanded-trailing.png",
        "Expanded trailing accessory",
        "1280×800. Glass, dark theme. Expanded trailing content keeps the previous destination as a compact circle.",
    ),
    (
        "10-opaque-fallback.png",
        "Opaque fallback",
        "1280×800. Dark opaque fallback, blur forced to 0, top and trailing slots visible. No backdrop filter.",
    ),
    (
        "11-two-destinations.png",
        "Two destinations",
        "1280×800. Glass, dark theme, Home and Library only.",
    ),
    (
        "12-five-destinations.png",
        "Five destinations",
        "1280×800. Glass, dark theme. Search is an ordinary destination, not a separate mode.",
    ),
    (
        "13-narrow-phone.png",
        "Narrow phone layout",
        "390×844. Glass, dark theme, both accessories, control header above the scrolling stage.",
    ),
    (
        "14-tablet.png",
        "Tablet layout",
        "1024×768. Glass, dark theme, both accessories. Controls sit in a side column because the width is above 840.",
    ),
    (
        "15-wide-desktop.png",
        "Wide desktop layout",
        "1280×800. Glass, dark theme, both accessories, controls in the side column.",
    ),
    (
        "16-interactive-controls.png",
        "Interactive example controls",
        "1280×800. Light theme, plain renderer, five destinations, trailing slot. The side column exposes style, minimization, accessories, destination count, blur, radius, and animation timings. The clearance line is the live onMetrics value.",
    ),
    (
        "17-iphone-status-bar.png",
        "iPhone simulator — title and status bar",
        "Earlier iPhone simulator check. SafeArea keeps the title below the status bar. This frame predates the refined indicator and is not a reference-theme capture.",
    ),
    (
        "17-reference-home.png",
        "Reference theme — Home selected",
        "390×844. referenceDark, not the general-purpose default. Glass, trailing search icon, placeholder library cards.",
    ),
    (
        "18-reference-minimized.png",
        "Reference theme — minimized",
        "390×844. referenceDark. Destination circle and trailing circle on opposite sides.",
    ),
    (
        "19-reference-top.png",
        "Reference theme — top accessory",
        "390×844. referenceDark. Placeholder accessory spans the dock above the navigation row.",
    ),
    (
        "20-reference-top-minimized.png",
        "Reference theme — minimized with top accessory",
        "390×844. referenceDark. The accessory sits between the destination circle and the trailing circle.",
    ),
    (
        "21-reference-search.png",
        "Reference theme — expanded trailing",
        "390×844. referenceDark. The previous destination stays as a circle beside the expanded trailing content.",
    ),
    (
        "22-centered-desktop.png",
        "Centered maximum width",
        "1280×800. General-purpose dark theme, 480 px maximum width, centered in the content slot.",
    ),
    (
        "23-media-expanded.png",
        "Media — expanded Now Playing",
        "LD-004R. 390×844. Fictional listening room with original cover art. Resting search and Now Playing above the expanded row.",
    ),
    (
        "24-media-minimized.png",
        "Media — minimized Now Playing",
        "390×844. Now Playing sits between the destination circle and the resting search circle.",
    ),
    (
        "25-search-expanded.png",
        "Search expanded beside the previous destination",
        "390×844. The field is open and focused. The previous destination stays a circle. The top accessory stays visible.",
    ),
    (
        "26-game-expanded.png",
        "Active game — expanded",
        "390×844. Fictional tabletop shelf. The active game is a LiquidAccessoryPill built by the example.",
    ),
    (
        "27-game-minimized.png",
        "Active game — minimized",
        "390×844. Title, player count, round, and Resume sit between the circles.",
    ),
    (
        "28-mission-expanded.png",
        "Active mission — expanded",
        "390×844. Fictional field desk. Progress and actions are application content on LiquidAccessoryPill.",
    ),
    (
        "29-mission-minimized.png",
        "Active mission — minimized",
        "390×844. Title, status, and progress remain while navigation is a circle.",
    ),
    (
        "30-custom-pill.png",
        "Custom pill content",
        "1280×800. The accessory builder reads the available width. It does not use a title and subtitle.",
    ),
    (
        "31-bare-widget.png",
        "Custom widget without a pill",
        "1280×800. The top slot is an ordinary widget.",
    ),
    (
        "32-media-light.png",
        "Media — light theme",
        "390×844. Light glass, Now Playing, resting search.",
    ),
    (
        "33-opaque-media.png",
        "Opaque media fallback",
        "390×844. Opaque fill, blur off, Now Playing and search still present.",
    ),
    (
        "34-media-scrolled.png",
        "Media — content under the dock",
        "LD-004R. 390×844. The catalog has scrolled. Album rows pass through the glass. Now Playing stays on the dock.",
    ),
]

BROWSER_STILLS = [
    (
        "ld004r-chrome-loaded.png",
        "Chrome — Media is the initial screen",
        "LD-004R, new. Running Chrome build. Listening room, original cover, Now Playing, and resting search. Captured after the app finished loading.",
    ),
    (
        "ld004r-wide-search-open.png",
        "Chrome — search open beside the previous destination",
        "LD-004R, new. Search is expanded next to Home. The field reads Find a recording. This frame is from before the plain-search width fix; the later plain capture is the settled macOS still.",
    ),
    (
        "ld004r-scrolled.png",
        "Chrome — catalog scrolling under the dock",
        "LD-004R, new. Wheel input on the Flutter canvas scrolled the album list. Rows pass under the glass. Search stays open beside the minimized destination.",
    ),
    (
        "ld004r-dismissed-minimized.png",
        "Chrome — search dismissed, dock minimized",
        "LD-004R, new. Dismiss restored the search circle. Scroll minimization put Now Playing between the destination circle and the search circle. Pier recording is moving under the glass.",
    ),
    (
        "ld004r-resized-1100.png",
        "Chrome — window resized",
        "LD-004R, new. Viewport set to 1100×800. Controls stay in the side column. The catalog and the minimized Now Playing row adapt.",
    ),
    (
        "ld004r-plain-settled.png",
        "Chrome — plain theme before the trailing-width fix",
        "LD-004R, new, historical for this pass. Plain while search was expanded and the dock was collapsed. The trailing slot stayed a circle, so the field disappeared. Glass restored it. The library now gives an expanded trailing slot the remaining width on plain as well.",
    ),
    (
        "ld004r-ios-media.png",
        "iPhone 17 Pro simulator — Media demonstration",
        "LD-004R, new. Running example on the iPhone 17 Pro simulator, iOS 26.5, 7:56. Media is the first screen. Original cover art passes under the glass. Now Playing and the resting search circle are visible. This frame does not include the software keyboard. The Simulator application was not available to drive taps, and computer-use screen recording was not granted, so the keyboard sequence was not captured.",
    ),
]

ANIMATIONS = [
    (
        "selection",
        "Selection transitions",
        "Dark glass, 1280×800. Home to Library, then Library to Create. Indicator duration 480 ms so the motion is visible. Playback is slower than the running animation.",
    ),
    (
        "scroll-minimize",
        "Scroll-driven minimization",
        "Dark glass. The list scrolls down and the dock collapses. Minimize duration 480 ms. The scroll lock from the previous selection is allowed to expire before the scroll starts.",
    ),
    (
        "expand",
        "Expansion",
        "Dark glass, starting collapsed. expand() opens the cluster.",
    ),
    (
        "tap-expand",
        "Tap to expand",
        "Dark glass, starting collapsed. A pointer tap is dispatched on the compact cluster, which calls expand().",
    ),
    (
        "style-switch",
        "Runtime glass to plain",
        "Dark theme, top and trailing slots. The style changes from glass to plain without resetting the selected destination.",
    ),
    (
        "trailing-expand",
        "Trailing accessory expansion",
        "Dark glass with a trailing slot. The slot expands and the previous destination stays as a compact circle.",
    ),
    (
        "top-reposition",
        "Top accessory repositioning",
        "referenceDark, top accessory and trailing search. Collapsing moves the accessory from above the bar into the gap between the two circles.",
    ),
    (
        "minimize-disabled",
        "Minimization disabled",
        "Dark glass with automatic minimization disabled. The list scrolls and the dock stays expanded.",
    ),
    (
        "media-minimize",
        "Now Playing minimization and reverse",
        "LD-004R. Fictional listening room. Now Playing and search collapse into the row, then expand back. Minimize duration 480 ms.",
    ),
    (
        "catalog-scroll",
        "Catalog scrolling under the dock",
        "LD-004R. 390×844 listening room. The album list scrolls and the rows pass under the glass dock.",
    ),
    (
        "rapid-interrupt",
        "Interrupted transitions",
        "referenceDark with both accessories. Collapse, expand, trailing expansion, and collapse again are reversed before each one settles.",
    ),
]


def gif_from_frames(folder: Path, destination: Path) -> int:
    frames = sorted(folder.glob("*.png"))
    if not frames:
        raise SystemExit(f"No frames in {folder}")
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-framerate",
            "10",
            "-i",
            str(folder / "%03d.png"),
            "-vf",
            "fps=10,scale=iw:ih:flags=lanczos,split[s0][s1];[s0]palettegen=stats_mode=diff[p];[s1][p]paletteuse",
            str(destination),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    return len(frames)


def crop_bottom(path: Path, height: int = 240) -> str:
    from PIL import Image
    import io

    image = Image.open(path).convert("RGB")
    top = max(0, image.height - height)
    crop = image.crop((0, top, image.width, image.height))
    scale = 2
    crop = crop.resize((crop.width * scale, crop.height * scale), Image.Resampling.NEAREST)
    buffer = io.BytesIO()
    crop.save(buffer, format="PNG")
    return base64.b64encode(buffer.getvalue()).decode("ascii")


def main() -> None:
    sections = []
    for file_name, title, detail in STILLS:
        path = REVIEW / file_name
        if not path.exists():
            if file_name == "17-iphone-status-bar.png":
                continue
            raise SystemExit(f"Missing still: {path}")
        encoded = base64.b64encode(path.read_bytes()).decode("ascii")
        sections.append(
            f"""
            <figure>
              <figcaption>
                <h2>{html.escape(title)}</h2>
                <p>{html.escape(detail)}</p>
              </figcaption>
              <img src="data:image/png;base64,{encoded}" alt="{html.escape(title)}">
            </figure>
            """
        )

    crops = []
    for file_name, title, _detail in STILLS:
        if not file_name.startswith(
            (
                "17-reference",
                "18-reference",
                "19-reference",
                "20-reference",
                "21-reference",
                "23-media",
                "24-media",
                "25-search",
                "26-game",
                "27-game",
                "28-mission",
                "29-mission",
                "30-custom",
                "31-bare",
                "32-media",
                "33-opaque",
                "34-media",
            )
        ):
            continue
        path = REVIEW / file_name
        if not path.exists():
            continue
        encoded = crop_bottom(path)
        crops.append(
            f"""
            <figure>
              <figcaption>
                <h2>{html.escape(title)} — dock crop</h2>
                <p>Bottom 240 logical pixels, shown at 2×. LD-004R demonstration scenes use original cover art drawn in the example.</p>
              </figcaption>
              <img src="data:image/png;base64,{encoded}" alt="{html.escape(title)} crop">
            </figure>
            """
        )

    animations = []
    for name, title, detail in ANIMATIONS:
        gif_path = REVIEW / f"{name}.gif"
        count = gif_from_frames(REVIEW / "frames" / name, gif_path)
        encoded = base64.b64encode(gif_path.read_bytes()).decode("ascii")
        animations.append(
            f"""
            <figure>
              <figcaption>
                <h2>{html.escape(title)}</h2>
                <p>{html.escape(detail)} {count} frames.</p>
              </figcaption>
              <img src="data:image/gif;base64,{encoded}" alt="{html.escape(title)}">
            </figure>
            """
        )

    browser = []
    for file_name, title, detail in BROWSER_STILLS:
        path = BROWSER / file_name
        if not path.exists():
            continue
        encoded = base64.b64encode(path.read_bytes()).decode("ascii")
        browser.append(
            f"""
            <figure>
              <figcaption>
                <h2>{html.escape(title)}</h2>
                <p>{html.escape(detail)}</p>
              </figcaption>
              <img src="data:image/png;base64,{encoded}" alt="{html.escape(title)}">
            </figure>
            """
        )

    document = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Liquid Dock LD-004R visual review</title>
  <style>
    body {{ margin: 0; font: 16px/1.45 Georgia, serif; background: #f4f1ea; color: #161616; }}
    main {{ max-width: 1100px; margin: 0 auto; padding: 32px 20px 80px; }}
    h1 {{ font-size: 34px; margin-bottom: 8px; }}
    h2 {{ font-size: 22px; margin: 0 0 6px; }}
    figure {{ margin: 28px 0; padding: 16px; background: white; border: 1px solid #ddd; }}
    img {{ width: 100%; height: auto; background: #111; }}
    .note {{ background: #fff; border: 1px solid #ddd; padding: 16px; }}
  </style>
</head>
<body>
<main>
  <h1>Liquid Dock — LD-004R visual review</h1>
  <div class="note">
    <p>This gallery is the LD-004R candidate. It continues from the provisionally accepted commit <code>003094b391902112921c0577edaacd50eb9427c3</code>. The macOS stills and recordings in this file were recaptured for this pass. The earlier self-contained file <code>ld-004-visual-review.html</code> is the retained LD-004 gallery. <code>17-iphone-status-bar.png</code> is an older simulator frame and is not part of this recapture.</p>
    <p>These images are captures of the running example, not mockups and not widget-test goldens. Widget-test goldens use Flutter's test font and are stored separately under <code>test/goldens/</code>. This pass is accessory and showcase behavior. It is not a claim of complete reference-application parity.</p>
    <p>Scenes 01–16 and 22 use the general-purpose example theme. Scenes 23–34 are the media, game, and mission demonstrations: original cover art drawn in the example, fictional titles, and enough rows to scroll under the glass. Lab remains the technical panel stage. No reference-application photos, names, or branding are in these frames.</p>
    <p>The Chrome section is new for LD-004R. Those frames come from a running web build in Chrome. Automated canvas clicks missed the experience chips until the click landed on the chip in viewport coordinates. That miss was the browser tool's coordinate space and Flutter's semantics overlay, not a failure of the experience switch. The plain-theme frame in that section was taken before the trailing-width correction.</p>
    <p>The dock is mounted in the content slot. On wide layouts it does not run under the control column. A maximum width, when set, centers inside that slot.</p>
  </div>
  <h2>Stills</h2>
  {''.join(sections)}
  <h2>Dock crops</h2>
  {''.join(crops)}
  <h2>Animations</h2>
  {''.join(animations)}
  <h2>Chrome interaction, LD-004R</h2>
  {''.join(browser)}
</main>
</body>
</html>
"""
    OUT.write_text(document)
    print(OUT)


if __name__ == "__main__":
    main()
