# Royal Widgets

Glassmorphic macOS desktop widgets in dark royal blue: motivational quotes in script lettering, a clean clock and live weather. Built with SwiftUI and WidgetKit.

## Screenshots

**Widgets** (quote, weather and clock, in small and medium sizes)

<img src="docs/widgets.png" alt="Royal Widgets: quote, weather and clock widgets on a royal blue desktop" width="720">

**Companion app**

<img src="docs/app.png" alt="Royal Widgets companion app with the quote browser" width="720">

## Features

- **Quote widget**: short, original quotes about discipline, the gym and tech, shown in an elegant script font. A new quote every two hours. Pick a category (All, Discipline, Gym, Tech) per widget.
- **Clock widget**: a thin, minimal clock with the date in script lettering.
- **Weather widget**: current temperature, conditions, high and low for any city. Type the city right in the widget settings.
- **Glass styling**: transparent blur backgrounds in two styles, *Frosted* (dark royal blue text on light glass) and *Midnight* (blue-tinted dark glass with light text). Switch per widget.
- **Companion app**: a blurred, transparent window with a quote browser, widget instructions and real Liquid Glass on macOS 26.
- **Optional Royal Blue theme**: one click switches your Mac to Dark Mode, blue accent and a generated dark royal-blue wallpaper. Your previous settings are saved and can be restored at any time.

## Requirements

- A Mac running macOS 14 or later (the Liquid Glass effect in the app needs macOS 26)
- Xcode 15 or later
- A free Apple ID for code signing (no paid developer account needed to run it on your own Mac)

## Build and run

1. Open `RoyalWidgets.xcodeproj` in Xcode.
2. In **Signing & Capabilities**, select your **Team** for both targets (`RoyalWidgets` and `RoyalWidgetsWidget`). Both must use the same team.
3. App target `RoyalWidgets`:
   - remove **App Sandbox** (needed only for the optional theme feature)
   - under Hardened Runtime, enable **Apple Events**
   - in the Info tab, add `Privacy - AppleEvents Sending Usage Description`
4. Widget target `RoyalWidgetsWidget`: keep **App Sandbox** and enable **Outgoing Connections (Client)** (needed for the weather).
5. Press **Cmd+R**. Then right-click the desktop, choose **Edit Widgets**, and search for "Royal".

For the royal blue to stay visible on the desktop, set **System Settings → Desktop & Dock → Widget style → Full-color**.

## Fonts

The widgets look for **Gustavo Autograph** first. If it is not installed, they fall back to **Snell Roundhand**, which ships with macOS, so everything works out of the box.

To use Gustavo Autograph, install the font in Font Book, check its PostScript name (Font Book → Cmd+I), and put that name first in `ScriptFont.swift`. Please check the font's license before redistributing it with your own build. The font file is not included in this repository.

## Project structure

```
RoyalWidgets/            App target
  RoyalQuotesApp.swift   App entry, transparent blurred window
  ContentView.swift      Quotes, Widgets and Theme pages
  ThemeManager.swift     Optional Royal Blue system theme (with restore)
  Palette.swift          Royal blue color palette (shared with the widgets)
  ScriptFont.swift       Script font resolver with fallbacks (shared)
  Quotes.swift           Quote library by category (shared)

RoyalWidgetsWidget/      Widget extension target
  RoyalWidgetsBundle.swift
  QuoteWidget.swift
  ClockWidget.swift
  WeatherWidget.swift
  WidgetStyle.swift      Glass styles, backgrounds and widget settings
```

The three files marked *shared* belong to both targets.

## Customize

- **Add quotes**: edit the lists in `Quotes.swift`. Keep a comma after every line except the last. Quotes are in English on purpose, because most script fonts do not include Romanian diacritics (ă, â, î, ș, ț).
- **Colors**: change the values in `Palette.swift`.
- **Rotation speed**: change the `step` value (hours per quote) in `QuoteWidget.swift`.

## Credits

- Weather data by [Open-Meteo.com](https://open-meteo.com/) (free API, no key required, licensed CC BY 4.0).
- Quotes in this project are original.

## Notes

- macOS does not allow a custom RGB accent color, so the optional theme uses the closest real combination: Dark Mode, the blue accent color and a generated wallpaper.
- Weather is fetched by the widget itself. If it shows "Weather unavailable", check the city name and your connection.
