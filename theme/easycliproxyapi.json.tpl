{
  "schemaVersion": 1,
  "id": "omarchy-current",
  "name": {
    "en": "Omarchy Current"
  },
  "description": {
    "en": "Follows the active Omarchy palette and wallpaper"
  },
  "appearance": "{{ theme_type }}",
  "windowBackground": "{{ background }}",
  "windowMaterial": "solid",
  "assets": {
    "backdropImage": "assets/backdrop.webp"
  },
  "backdrop": {
    "layers": [
      {
        "kind": "radial",
        "center": [50, 18],
        "size": [95, 65],
        "stops": [
          { "color": "{{ accent }}26", "at": 0 },
          { "color": "{{ accent }}00", "at": 100 }
        ]
      },
      {
        "kind": "linear",
        "angle": 135,
        "stops": [
          { "color": "{{ background }}E6", "at": 0 },
          { "color": "{{ mix background foreground 4% }}D9", "at": 55 },
          { "color": "{{ mix background accent 10% }}D9", "at": 100 }
        ]
      }
    ],
    "sidebar": "{{ mix background foreground 3% }}B8",
    "panel": "{{ mix background foreground 8% }}C9",
    "inset": "{{ mix background foreground 4% }}B3",
    "hover": "{{ mix background accent 18% }}CC",
    "imagePosition": [50, 50]
  },
  "tokens": {
    "workspaceBackground": "{{ background }}",
    "surface": "{{ mix background foreground 8% }}",
    "softSurface": "{{ mix background foreground 12% }}",
    "hoverBackground": "{{ mix background accent 18% }}",
    "textPrimary": "{{ foreground }}",
    "textSecondary": "{{ mix foreground background 12% }}",
    "textTertiary": "{{ mix foreground background 25% }}",
    "textMuted": "{{ mix foreground background 42% }}",
    "border": "{{ mix background foreground 28% }}",
    "borderSubtle": "{{ mix background foreground 15% }}",
    "borderStrong": "{{ muted }}",
    "borderHover": "{{ accent }}",
    "panelShadow": "{{ background }}66",
    "accent": "{{ accent }}",
    "accentStrong": "{{ mix accent foreground 20% }}",
    "accentSoft": "{{ mix background accent 16% }}",
    "accentContrast": "{{ background }}",
    "accentShadow": "{{ accent }}40",
    "focusRing": "{{ accent }}",
    "meterLow": "{{ green }}",
    "meterMedium": "{{ yellow }}",
    "meterHigh": "{{ bright_red }}",
    "primaryButtonBackground": "{{ accent }}",
    "primaryButtonHoverBackground": "{{ mix accent foreground 20% }}",
    "primaryButtonText": "{{ background }}",
    "primaryButtonBorder": "{{ accent }}",
    "primaryButtonHoverBorder": "{{ mix accent foreground 20% }}",
    "controlActiveBackground": "{{ accent }}",
    "controlActiveThumb": "{{ background }}",
    "controlThumb": "{{ muted }}",
    "sidebarBackground": "{{ mix background foreground 3% }}",
    "sidebarText": "{{ mix foreground background 12% }}",
    "sidebarTextStrong": "{{ foreground }}",
    "sidebarTextMuted": "{{ mix foreground background 42% }}",
    "sidebarBorder": "{{ mix background foreground 18% }}",
    "sidebarHover": "{{ mix background foreground 10% }}",
    "sidebarSelected": "{{ selection_background }}",
    "sidebarSelectedBorder": "{{ accent }}66",
    "sidebarSelectedShadow": "{{ background }}66",
    "popoverBackground": "{{ mix background foreground 8% }}",
    "overlaySoftSurface": "{{ mix background foreground 12% }}",
    "overlayHoverBackground": "{{ mix background accent 18% }}",
    "scrim": "{{ background }}B3",
    "radiusSmall": "6px",
    "radiusMedium": "10px",
    "radiusLarge": "14px",
    "radiusFull": "9999px",
    "controlBorderWidth": "1px",
    "cardBorderWidth": "1px",
    "shadowExtraSmall": "0 1px 2px {{ background }}66",
    "shadowSmall": "0 2px 6px {{ background }}80",
    "shadowMedium": "0 6px 16px {{ background }}99",
    "shadowLarge": "0 14px 36px {{ background }}B3",
    "shadowPopover": "0 10px 28px {{ background }}B3, 0 0 0 1px {{ accent }}33",
    "shadowDialog": "0 24px 64px {{ background }}CC, 0 0 0 1px {{ accent }}40",
    "shadowSpotlight": "0 0 0 1px {{ accent }}80, 0 0 24px {{ accent }}40"
  }
}
