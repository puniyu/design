use puniyu_styles::{color, font, icon, motion, radius, shadow, size};

fn block(selector: &str) -> &'static str {
    include_str!("../theme.scss")
        .split_once(selector)
        .unwrap_or_else(|| panic!("missing {selector}"))
        .1
        .split_once('{')
        .unwrap()
        .1
        .split(['{', '}'])
        .next()
        .unwrap()
}

fn property<'a>(block: &'a str, name: &str) -> &'a str {
    block
        .split(';')
        .filter_map(|line| line.trim().strip_prefix("--p-")?.split_once(':'))
        .find(|(key, _)| key.trim() == name)
        .unwrap_or_else(|| panic!("missing --p-{name}"))
        .1
        .trim()
}

#[test]
fn colors() {
    let root = block(":root");
    let light = block(":where(:root, [data-theme='light'])");
    let dark = block("@mixin dark");
    for (name, pair) in [
        ("primary", color::PRIMARY),
        ("primary-foreground", color::PRIMARY_FOREGROUND),
        ("primary-hover", color::PRIMARY_HOVER),
        ("primary-active", color::PRIMARY_ACTIVE),
        ("surface", color::SURFACE),
        ("surface-raised", color::SURFACE_RAISED),
        ("surface-muted", color::SURFACE_MUTED),
        ("border", color::BORDER),
        ("overlay", color::OVERLAY),
        ("accent-background", color::ACCENT_BACKGROUND),
        ("accent-foreground", color::ACCENT_FOREGROUND),
        ("info-background", color::INFO_BACKGROUND),
        ("info-foreground", color::INFO_FOREGROUND),
        ("success-background", color::SUCCESS_BACKGROUND),
        ("success-foreground", color::SUCCESS_FOREGROUND),
        ("warning-background", color::WARNING_BACKGROUND),
        ("warning-foreground", color::WARNING_FOREGROUND),
        ("surface-hover", color::SURFACE_HOVER),
        ("surface-active", color::SURFACE_ACTIVE),
        ("border-control", color::BORDER_CONTROL),
        ("foreground", color::FOREGROUND),
        ("foreground-secondary", color::FOREGROUND_SECONDARY),
        ("focus", color::FOCUS),
        ("disabled-background", color::DISABLED_BACKGROUND),
        ("disabled-foreground", color::DISABLED_FOREGROUND),
        ("danger-background", color::DANGER_BACKGROUND),
        ("danger-foreground", color::DANGER_FOREGROUND),
        ("checked-border", color::CHECKED_BORDER),
    ] {
        for (theme, rgb, alpha) in [
            (light, pair.light, color::OVERLAY_ALPHA_LIGHT),
            (dark, pair.dark, color::OVERLAY_ALPHA_DARK),
        ] {
            let value = property(
                if name.starts_with("primary") {
                    root
                } else {
                    theme
                },
                name,
            );
            let value = match value
                .strip_prefix("var(--p-")
                .and_then(|s| s.strip_suffix(')'))
            {
                Some(reference) => property(root, reference),
                None => value,
            };
            let mut hex = value.strip_prefix('#').unwrap().to_ascii_lowercase();
            if hex.len() == 3 {
                hex = hex.chars().flat_map(|c| [c, c]).collect();
            }
            let expected = if name == "overlay" {
                format!("{rgb:06x}{alpha:02x}")
            } else {
                format!("{rgb:06x}")
            };
            assert_eq!(hex, expected, "--p-{name}");
        }
    }
}

#[test]
fn dimensions() {
    let root = block(":root");
    for (name, px) in [
        ("size-sm", size::SM),
        ("size-md", size::MD),
        ("size-lg", size::LG),
        ("icon-sm", icon::SM),
        ("icon-md", icon::MD),
        ("icon-lg", icon::LG),
        ("radius-md", radius::MD),
        ("radius-lg", radius::LG),
    ] {
        assert_eq!(property(root, name), format!("{px}px"), "--p-{name}");
    }
}

#[test]
fn fonts() {
    let fonts = block(":where(:root, [lang])");
    for (scope, family) in [
        (fonts, font::CJK),
        (block(":lang(zh-Hant"), font::CJK_TC),
        (block(":lang(ja)"), font::JA),
    ] {
        assert_eq!(property(scope, "font-cjk").trim_matches('\''), family);
    }
    for (name, family) in [
        ("font-heading", font::HEADING),
        ("font-sans", font::SANS),
        ("font-mono", font::MONO),
    ] {
        assert_eq!(
            property(fonts, name)
                .split(',')
                .next()
                .unwrap()
                .trim_matches('\''),
            family,
            "--p-{name}"
        );
    }
    assert_eq!(
        property(fonts, "font-label"),
        format!(
            "{} {}px/{} var(--p-font-sans)",
            font::LABEL_WEIGHT,
            font::LABEL_SIZE,
            font::LABEL_LINE_HEIGHT
        )
    );
}

#[test]
fn shadows_and_motion() {
    let root = block(":root");
    for (name, s) in [("shadow-md", shadow::MD), ("shadow-lg", shadow::LG)] {
        assert_eq!(
            property(root, name),
            format!(
                "0 {}px {}px rgb(0 0 0 / {}%)",
                s.offset_y, s.blur, s.opacity_percent
            ),
            "--p-{name}"
        );
    }
    for (name, t) in [
        ("transition-fast", motion::FAST),
        ("transition-overlay", motion::OVERLAY),
    ] {
        let [a, b, c, d] = t.easing;
        assert_eq!(
            property(root, name),
            format!("{}ms cubic-bezier({a}, {b}, {c}, {d})", t.duration_ms),
            "--p-{name}"
        );
    }
}
