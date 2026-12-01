defmodule Lambdapad.Html.Wordpress.Theme do
  @behaviour :pinchpi_extension

  alias Lambdapad.Html.Wordpress

  @default_html_lang "en"

  @impl true
  def name, do: "wordpress_theme"

  @impl true
  def functions do
    [
      "add_action",
      "add_filter",
      "apply_filters",
      "bloginfo",
      "body_class",
      "esc_attr",
      "esc_html",
      "esc_html_e",
      "esc_url",
      "get_bloginfo",
      "get_body_class",
      "get_footer",
      "get_header",
      "get_language_attributes",
      "get_sidebar",
      "get_template_directory",
      "get_template_directory_uri",
      "get_template_part",
      "get_theme_mod",
      "has_custom_logo",
      "has_nav_menu",
      "language_attributes",
      "wp_body_open",
      "wp_footer",
      "wp_head",
      "__",
      "_e"
    ]
  end

  @impl true
  def dispatch("add_action", _args, ctx), do: {:ok, true, ctx}
  def dispatch("add_filter", _args, ctx), do: {:ok, true, ctx}

  def dispatch("apply_filters", [_tag, value | _], ctx), do: {:ok, value, ctx}
  def dispatch("apply_filters", _args, ctx), do: {:ok, true, ctx}

  def dispatch("esc_attr", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_html", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_url", [url | _], ctx), do: {:ok, url, ctx}

  def dispatch("esc_html_e", [text | _], ctx) do
    {:ok, :undefined, write_out(ctx, to_str(text))}
  end

  def dispatch("__", [text | _], ctx), do: {:ok, text, ctx}

  def dispatch("_e", [text | _], ctx) do
    {:ok, :undefined, write_out(ctx, to_str(text))}
  end

  def dispatch("get_header", args, ctx) do
    template = get_global(ctx, "_TEMPLATE")
    name = first_str(args)
    file = if name == "", do: "header.php", else: "header-#{name}.php"
    include_php(ctx, Wordpress.get_path(template, file))
  end

  def dispatch("get_footer", args, ctx) do
    template = get_global(ctx, "_TEMPLATE")
    name = first_str(args)
    file = if name == "", do: "footer.php", else: "footer-#{name}.php"
    include_php(ctx, Wordpress.get_path(template, file))
  end

  def dispatch("get_sidebar", args, ctx) do
    template = get_global(ctx, "_TEMPLATE")
    name = first_str(args)
    file = if name == "", do: "sidebar.php", else: "sidebar-#{name}.php"
    include_php(ctx, Wordpress.get_path(template, file))
  end

  def dispatch("get_language_attributes", _args, ctx) do
    config = php_to_map(get_global(ctx, "_CONFIG"))
    html_lang = Map.get(config, "html_lang", @default_html_lang)
    {:ok, "xml:lang='#{html_lang}'", ctx}
  end

  def dispatch("language_attributes", args, ctx) do
    {:ok, attrs, ctx1} = dispatch("get_language_attributes", args, ctx)
    {:ok, :undefined, write_out(ctx1, attrs)}
  end

  def dispatch("get_theme_mod", [_name | rest], ctx) do
    default = List.first(rest, false)
    {:ok, default, ctx}
  end

  def dispatch("get_template_part", [slug | rest], ctx) do
    template = get_global(ctx, "_TEMPLATE")

    file =
      case rest do
        [name | _] when is_binary(name) and name != "" -> "#{slug}-#{name}.php"
        _ -> "#{slug}.php"
      end

    include_php(ctx, Wordpress.get_path(template, file))
  end

  def dispatch("has_custom_logo", _args, ctx), do: {:ok, false, ctx}
  def dispatch("has_nav_menu", _args, ctx), do: {:ok, false, ctx}

  def dispatch("get_template_directory", _args, ctx) do
    dir =
      ctx
      |> get_global("_TEMPLATE")
      |> to_str()
      |> Path.dirname()

    {:ok, dir, ctx}
  end

  def dispatch("get_template_directory_uri", _args, ctx) do
    {:ok, "", ctx}
  end

  def dispatch("bloginfo", args, ctx) do
    key = first_str(args)
    {:ok, val, ctx1} = dispatch("get_bloginfo", [key, "display"], ctx)
    {:ok, :undefined, write_out(ctx1, to_str(val))}
  end

  def dispatch("get_bloginfo", args, ctx) do
    key = first_str(args)
    config = php_to_map(get_global(ctx, "_CONFIG"))
    wordpress = php_to_map(config["wordpress"])
    blog = php_to_map(config["blog"])
    lambdapad = php_to_map(config["lambdapad"])

    val =
      case key do
        "" -> wordpress["name"] || blog["name"] || :undefined
        "name" -> wordpress["name"] || blog["name"] || :undefined
        "url" -> wordpress["home_url"] || blog["url"] || :undefined
        "wpurl" -> wordpress["site_url"] || blog["url"] || :undefined
        "charset" -> wordpress["charset"] || "UTF-8"
        "version" -> lambdapad["vsn"]
        other -> wordpress[other] || :undefined
      end

    {:ok, val, ctx}
  end

  def dispatch("body_class", args, ctx) do
    {:ok, classes, ctx1} = dispatch("get_body_class", args, ctx)
    list = classes |> :pinchpi_array.values() |> Enum.map(&to_str/1)
    {:ok, :undefined, write_out(ctx1, "class='#{Enum.join(list, " ")}'")}
  end

  def dispatch("get_body_class", _args, ctx) do
    arr =
      ["home", "blog"]
      |> Enum.reduce(:pinchpi_array.new(), fn c, acc -> :pinchpi_array.append(acc, c) end)

    {:ok, arr, ctx}
  end

  def dispatch("wp_head", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("wp_body_open", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("wp_footer", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch(_name, _args, _ctx), do: :error

  defp get_global(ctx, name) do
    case :pinchpi_context.find_var(ctx, {:global, name}) do
      {:ok, val} -> val
      :error -> :undefined
    end
  end

  defp write_out(ctx, bin) when is_binary(bin) do
    :pinchpi_context.write_output(ctx, bin)
  end

  defp include_php(ctx, path) do
    node = %{
      __struct__: :"Elixir.PinchPi.AST.BinaryOp",
      op: :include,
      left: %{value: :include},
      right: %{
        __struct__: :"Elixir.PinchPi.AST.Literal",
        kind: :string,
        value: path,
        line: 0
      },
      line: 0
    }

    {res, ctx1} = :pinchpi_eval.eval_expr(node, ctx)
    {:ok, res, ctx1}
  end

  defp first_str([v | _]) when is_binary(v), do: v
  defp first_str(_), do: ""

  defp to_str(:undefined), do: ""
  defp to_str(v) when is_binary(v), do: v
  defp to_str(v), do: :pinchpi_eval.to_php_string(v)

  defp php_to_map(%{__struct__: :"Elixir.PinchPi.Runtime.Array"} = arr) do
    arr
    |> :pinchpi_array.to_list()
    |> Map.new()
  end

  defp php_to_map(m) when is_map(m), do: m
  defp php_to_map(_), do: %{}
end
