// Git-tracked Zen Browser native Linux transparency & Transparent Zen mod preferences.
// Source: ~/Nixos/dotfiles/zen/user.js (applied via Home Manager activation).
// Styling only — profiles, tabs, bookmarks, and session state are never tracked.

// Enable native Wayland/Linux window & webview transparency in Zen
user_pref("zen.widget.linux.transparency", true);
user_pref("browser.tabs.allow_transparent_browser", true);

// Keep transparency active when Zen is unfocused on Linux
user_pref("zen.view.grey-out-inactive-windows", false);

// Allow userChrome.css and alpha-hex custom theme colors
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("zen.theme.gradient.show-custom-colors", true);

// Transparent Zen mod (sameerasw) styling preferences
// Override Zen's opaque default dark surface with a translucent Void glass tint
user_pref("mod.sameerasw.zen_bg_color_enabled", true);
user_pref("mod.sameerasw.zen_transparency_color", "rgba(0, 0, 0, 0.35)");
user_pref("mod.sameerasw_zen_light_tint", "2");
user_pref("mod.sameerasw.zen_transparent_sidebar_enabled", true);
user_pref("mod.sameerasw.zen_transparent_glance_enabled", true);
user_pref("mod.sameerasw.zen_tab_switch_anim", true);
user_pref("mod.sameerasw_zen_animations", "1");
