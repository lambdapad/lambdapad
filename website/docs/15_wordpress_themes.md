id: wordpress-themes
date: 2026-12-13
title: WordPress Themes (Experimental)
group: Core Concepts

> [!WARNING]
> WordPress theme support via [PinchPi](https://projects.altenwald.com/projects/pinchpi) is experimental and targets **classic PHP WordPress themes**. Block / Full Site Editing (FSE) themes (such as Twenty Twenty-Four or Twenty Twenty-Five) are not supported yet.

Lambdapad can render classic WordPress PHP themes directly on the BEAM without installing PHP or MySQL, using `format: :wordpress`.

## Configuration in `lambdapad.exs`

Place your WordPress theme directory under `templates/` and set `format: :wordpress` in your `pages` block:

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

## Mapping WordPress Settings in `config.toml`

Values that WordPress normally reads from its database (`get_bloginfo`, `get_option`, `get_theme_mod`, `wp_nav_menu`, `dynamic_sidebar`) can be configured under `[wordpress]` in `config.toml`:

```toml
[wordpress]
name = "Lambdapad Blog"
description = "Static site powered by Lambdapad & PinchPi"
html_lang = "en"

[wordpress.options]
# Passed to get_option($key, $default)

[wordpress.theme_mods]
colorscheme = "dark"

[[wordpress.menus.primary]]
title = "Home"
url = "/"

[[wordpress.sidebars.sidebar-1]]
title = "About"
html = "<p>Static site powered by Lambdapad.</p>"
```

## Trying the Sample

See `samples/wordpress` in the repository. By default it uses the bundled **Hemingway** theme, and you can also test **Twenty Twenty-One**, **Twenty Seventeen**, **GeneratePress**, or **Astra** by setting `WP_THEME`:

```bash
cd samples/wordpress
WP_THEME=generatepress ../../lpad
```
