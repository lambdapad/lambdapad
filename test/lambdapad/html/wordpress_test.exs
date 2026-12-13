defmodule Lambdapad.Html.WordpressTest do
  use ExUnit.Case, async: false

  alias Lambdapad.Html.Wordpress

  @tag :tmp_dir
  test "renders a WordPress theme template with header, footer, functions.php, and template parts",
       %{tmp_dir: dir} do
    theme_dir = Path.join([dir, "templates", "mytheme"])
    File.mkdir_p!(theme_dir)

    File.write!(Path.join(theme_dir, "functions.php"), """
    <?php
    function mytheme_greeting($name) {
      return "Hello, " . esc_html($name) . "!";
    }
    """)

    File.write!(Path.join(theme_dir, "header.php"), """
    <!DOCTYPE html>
    <html <?php language_attributes(); ?>>
    <head><title><?php bloginfo('name'); ?></title><?php wp_head(); ?></head>
    <body <?php body_class(); ?>><?php wp_body_open(); ?>
    """)

    File.write!(Path.join(theme_dir, "part-banner.php"), """
    <div class="banner"><?php echo mytheme_greeting($_BLOG['page']['title']); ?></div>
    """)

    File.write!(Path.join(theme_dir, "footer.php"), """
    <?php wp_footer(); ?></body></html>
    """)

    File.write!(Path.join(theme_dir, "single.php"), """
    <?php get_header(); ?>
    <main><?php get_template_part('part', 'banner'); ?></main>
    <?php get_footer(); ?>
    """)

    state = Wordpress.init("index", "mytheme/single.php", dir)

    config = %{
      "html_lang" => "es",
      "wordpress" => %{"name" => "Mi Blog"}
    }

    vars = %{"page" => %{"title" => "PinchPi"}}
    html = Wordpress.render(vars, state, config)

    assert html =~ "<html xml:lang='es'>"
    assert html =~ "<title>Mi Blog</title>"
    assert html =~ "<body class='home blog'>"
    assert html =~ "<div class=\"banner\">Hello, PinchPi!</div>"
    assert html =~ "</body></html>"
  end

  @tag :tmp_dir
  test "renders proplist vars/config and WordPress loop helpers", %{tmp_dir: dir} do
    theme_dir = Path.join([dir, "templates", "looptheme"])
    File.mkdir_p!(theme_dir)

    File.write!(Path.join(theme_dir, "single.php"), """
    <?php
    if ( is_admin() || is_rtl() ) {
      echo "SKIP";
    }
    while ( have_posts() ) :
      the_post();
    ?>
    <article id="post-<?php the_ID(); ?>" <?php post_class(); ?>>
      <?php the_title('<h1>', '</h1>'); ?>
      <div class="content"><?php the_content(); ?></div>
      <span><?php echo esc_html__('Next', 'looptheme'); ?></span>
    </article>
    <?php endwhile; ?>
    """)

    state = Wordpress.init("loop", "looptheme/single.php", dir)
    config = [{"html_lang", "en"}, {"wordpress", [{"name", "Proplist Blog"}]}]

    vars = [
      {"page",
       [
         {"id", 42},
         {"msg", "Hello Loop"},
         {"content", "<p>Body text</p>"}
       ]}
    ]

    html = Wordpress.render(vars, state, config)

    refute html =~ "SKIP"
    assert html =~ "<article id=\"post-42\""
    assert html =~ "<h1>Hello Loop</h1>"
    assert html =~ "<div class=\"content\"><p>Body text</p></div>"
    assert html =~ "<span>Next</span>"
  end

  @tag :tmp_dir
  test "captures PHP warnings into console errors without leaking into HTML", %{tmp_dir: dir} do
    theme_dir = Path.join([dir, "templates", "warntheme"])
    File.mkdir_p!(theme_dir)

    File.write!(Path.join(theme_dir, "single.php"), """
    <?php
    $a = [];
    $x = $a[null];
    echo "<p>Clean HTML</p>";
    """)

    state = Wordpress.init("warn", "warntheme/single.php", dir)

    io_out =
      ExUnit.CaptureIO.capture_io(fn ->
        html = Wordpress.render(%{}, state, %{})
        assert html == "<p>Clean HTML</p>"
      end)

    assert io_out =~ "Deprecated:"
  end

  @tag :tmp_dir
  test "reads options, theme_mods, menus, sidebars, and inline styles from config", %{
    tmp_dir: dir
  } do
    theme_dir = Path.join([dir, "templates", "cfgtheme"])
    File.mkdir_p!(theme_dir)

    File.write!(Path.join(theme_dir, "single.php"), """
    <?php
    add_action('wp_enqueue_scripts', function() {});
    wp_enqueue_style('main', '/style.css');
    wp_add_inline_style('main', 'body { color: #111; }');
    ?>
    <!DOCTYPE html>
    <html>
    <head><?php wp_head(); ?></head>
    <body>
      <span id="opt"><?php echo get_option('custom_opt', 'fallback'); ?></span>
      <span id="mod"><?php echo get_theme_mod('colorscheme', 'light'); ?></span>
      <?php if (has_nav_menu('primary')) { wp_nav_menu(['theme_location' => 'primary']); } ?>
      <?php if (is_active_sidebar('sidebar-1')) { dynamic_sidebar('sidebar-1'); } ?>
    </body>
    </html>
    """)

    state = Wordpress.init("cfg", "cfgtheme/single.php", dir)

    config = %{
      "wordpress" => %{
        "options" => %{"custom_opt" => "from-toml"},
        "theme_mods" => %{"colorscheme" => "dark"},
        "menus" => %{
          "primary" => [
            %{"title" => "Home", "url" => "/"},
            %{"title" => "Blog", "url" => "/blog/"}
          ]
        },
        "sidebars" => %{
          "sidebar-1" => [
            %{"title" => "About", "html" => "<p>Sidebar text</p>"}
          ]
        }
      }
    }

    html = Wordpress.render(%{}, state, config)

    assert html =~ ~s(<style id="main-inline-css">\nbody { color: #111; }\n</style>)
    assert html =~ ~s(<span id="opt">from-toml</span>)
    assert html =~ ~s(<span id="mod">dark</span>)
    assert html =~ ~s(<a href="/">Home</a>)
    assert html =~ ~s(<a href="/blog/">Blog</a>)
    assert html =~ ~s(<h2 class="widget-title">About</h2><p>Sidebar text</p>)
  end
end
