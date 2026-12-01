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
end
