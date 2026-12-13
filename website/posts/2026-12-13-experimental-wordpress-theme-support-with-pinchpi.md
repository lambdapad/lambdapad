id: experimental-wordpress-theme-support-with-pinchpi
date: 2026-12-13
title: Experimental WordPress Theme Support in Lambdapad with PinchPi
author: manuel
type: Announcement
image: /images/blog/experimental-wordpress-theme-support-with-pinchpi.jpg

One of the biggest barriers when adopting a static site generator is designing templates from scratch. With [**PinchPi**](https://projects.altenwald.com/projects/pinchpi)—a PHP interpreter written in Erlang—Lambdapad now has **experimental support for classic WordPress themes**, letting you render real WordPress PHP templates directly on the BEAM with no PHP binary, no MySQL, and no server runtime.

<!--more-->

## Why WordPress Themes on the BEAM?

When we started looking at ways to make Lambdapad more accessible, two goals stood out:

1. **Lower the design barrier:** thousands of high-quality, open-source themes already exist in the [WordPress.org Theme Directory](https://wordpress.org/themes/).
2. **Keep everything static and self-contained:** instead of shelling out to `php-cgi` or running WordPress in Docker, [PinchPi](https://hex.pm/packages/pinchpi) evaluates the theme's PHP templates inside the Erlang VM, resolves hooks (`add_action`, `add_filter`, `do_action`, `apply_filters`), copies the theme's CSS/JS/font assets, and emits plain static HTML.

## How It Works in `lambdapad.exs` and `config.toml`

Using a WordPress theme only requires `set format: :wordpress` and pointing `template` to the theme's PHP entrypoint inside `templates/`:

```elixir
import Lambdapad

blog do
  config do
    set from: "config.toml"
  end

  pages "index" do
    set from: "pages/hello.md"
    set template: "hemingway/singular.php"
    set format: :wordpress
    set uri: "/"
    set var_name: "page"
  end
end
```

Because real WordPress themes pull site metadata, Customizer settings, menus, and sidebars from the database (`get_bloginfo`, `get_option`, `get_theme_mod`, `wp_nav_menu`, `dynamic_sidebar`), Lambdapad maps those directly from `[wordpress]` in `config.toml`:

```toml
[wordpress]
name = "Lambdapad Blog"
description = "Static site powered by Lambdapad & PinchPi"
html_lang = "en"

[[wordpress.menus.primary]]
title = "Home"
url = "/"

[[wordpress.menus.primary]]
title = "Blog"
url = "/blog/"

[[wordpress.sidebars.sidebar-1]]
title = "About Lambdapad"
html = "<p>Static website generator using Elixir or Erlang.</p>"
```

Theme options and `theme_mods` work the same way under `[wordpress.options]` and `[wordpress.theme_mods]`.

## Five Real WordPress Themes Tested

To validate the implementation beyond a toy template, we tested five real-world themes from WordPress.org—ranging from classic blog themes to complex multipurpose ones.

### 1. Hemingway

A clean, classic blog theme (currently used in `samples/wordpress`). Hero header, typography, post metadata, and footer render out of the box:

![Hemingway rendered with Lambdapad and PinchPi](/images/blog/wp-hemingway.png)

### 2. Twenty Twenty-One

WordPress's classic 2021 default theme renders with its signature sage-green palette, dark typography, navigation menu, and clean article layout:

![Twenty Twenty-One rendered with Lambdapad and PinchPi](/images/blog/wp-twentytwentyone.png)

### 3. Twenty Seventeen

Configuring `colorscheme = "dark"` under `[wordpress.theme_mods]` and footer sidebars (`sidebar-2`, `sidebar-3`) in `config.toml` activates Twenty Seventeen's dark stylesheet, top navigation, and footer widgets:

![Twenty Seventeen rendered with Lambdapad and PinchPi](/images/blog/wp-twentyseventeen.png)

### 4. GeneratePress

GeneratePress relies heavily on `apply_filters('generate_parse_attr', ...)` for layout classes and `wp_add_inline_style()` for dynamic CSS driven by `get_option('generate_settings')`. Mapping `[wordpress.options.generate_settings]` in `config.toml` produces the full layout, colors, navigation bar, and right sidebar:

![GeneratePress rendered with Lambdapad and PinchPi](/images/blog/wp-generatepress.png)

### 5. Astra

Astra loads an extensive tree of compatibility modules and hook-driven template parts. With object-method callbacks in `add_action`/`add_filter` and `SCRIPT_DEBUG` defined, Astra renders the article title, author metadata, Markdown body, and main stylesheet:

![Astra rendered with Lambdapad and PinchPi](/images/blog/wp-astra.png)

## Current Scope and Limitations

This feature is **experimental** and aimed specifically at **classic PHP WordPress themes**:

- **Block / Full Site Editing (FSE) themes** (such as Twenty Twenty-Four or Twenty Twenty-Five) use HTML block templates rather than classic PHP loops and are not supported yet.
- **Multipurpose themes** with deep Customizer or plugin integrations may require additional WordPress helper shims or `[wordpress.options]` entries in `config.toml`.
- **Theme JavaScript** that expects `jQuery` or WordPress REST endpoints is not automatically bundled unless provided by the theme.

## Help Us Expand Theme Support

We will keep expanding the WordPress helper layer and documenting supported themes as `PinchPi` and Lambdapad evolve. Give it a try with `samples/wordpress`, and if you want to collaborate or contribute—whether by reporting a theme that does not render yet, requesting missing WordPress helpers, or adding them yourself—feel free to [open an issue](https://github.com/lambdapad/lambdapad/issues) or submit a [pull request](https://github.com/lambdapad/lambdapad/pulls) on GitHub!
