defmodule Lambdapad.Html.Wordpress.Theme do
  @moduledoc """
  WordPress template helpers and PHP runtime shims exposed to PinchPi.
  """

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
      "add_theme_support",
      "absint",
      "apply_filters",
      "bloginfo",
      "body_class",
      "comments_open",
      "comments_popup_link",
      "comments_template",
      "current_theme_supports",
      "current_user_can",
      "did_action",
      "do_action",
      "doing_action",
      "doing_filter",
      "dynamic_sidebar",
      "edit_post_link",
      "esc_attr",
      "esc_attr__",
      "esc_attr_e",
      "esc_attr_x",
      "esc_html",
      "esc_html__",
      "esc_html_e",
      "esc_html_x",
      "esc_js",
      "esc_textarea",
      "esc_url",
      "esc_url_raw",
      "get_author_posts_url",
      "get_bloginfo",
      "get_body_class",
      "get_comments_number",
      "get_edit_post_link",
      "get_footer",
      "get_header",
      "get_header_image",
      "get_language_attributes",
      "get_next_post",
      "get_option",
      "get_parent_theme_file_path",
      "get_parent_theme_file_uri",
      "get_permalink",
      "get_post_format",
      "get_post_meta",
      "get_post_class",
      "get_post_type",
      "get_post_types",
      "get_previous_post",
      "get_queried_object_id",
      "get_search_form",
      "get_sidebar",
      "get_stylesheet_directory",
      "get_stylesheet_directory_uri",
      "get_stylesheet_uri",
      "get_taxonomies",
      "get_template_directory",
      "get_template_directory_uri",
      "get_template_part",
      "get_the_author",
      "get_the_author_meta",
      "get_the_category",
      "get_the_content",
      "get_the_date",
      "get_the_id",
      "get_the_modified_date",
      "get_the_modified_time",
      "get_the_title",
      "get_theme_file_path",
      "get_theme_file_uri",
      "get_theme_mod",
      "has_action",
      "has_category",
      "has_custom_logo",
      "has_filter",
      "has_nav_menu",
      "has_post_thumbnail",
      "has_tag",
      "have_posts",
      "home_url",
      "is_active_sidebar",
      "is_admin",
      "is_archive",
      "is_attachment",
      "is_author",
      "is_category",
      "is_child_theme",
      "is_customize_preview",
      "is_date",
      "is_404",
      "is_front_page",
      "is_home",
      "is_page",
      "is_page_template",
      "is_paged",
      "is_post_type_archive",
      "is_rtl",
      "is_search",
      "is_single",
      "is_singular",
      "is_sticky",
      "is_tag",
      "is_tax",
      "language_attributes",
      "post_class",
      "post_password_required",
      "post_type_supports",
      "remove_action",
      "remove_filter",
      "sanitize_html_class",
      "sanitize_key",
      "sanitize_text_field",
      "sanitize_title",
      "setup_postdata",
      "the_id",
      "the_author_posts_link",
      "the_category",
      "the_content",
      "the_custom_header_markup",
      "the_custom_logo",
      "the_excerpt",
      "the_permalink",
      "the_post",
      "the_post_navigation",
      "the_tags",
      "the_time",
      "the_title",
      "trailingslashit",
      "untrailingslashit",
      "version_compare",
      "wp_add_inline_script",
      "wp_add_inline_style",
      "wp_body_open",
      "wp_doing_ajax",
      "wp_doing_cron",
      "wp_enqueue_script",
      "wp_enqueue_style",
      "wp_footer",
      "wp_get_attachment_image_url",
      "wp_get_theme",
      "wp_head",
      "wp_installing",
      "wp_is_json_request",
      "wp_json_encode",
      "wp_kses",
      "wp_kses_data",
      "wp_kses_post",
      "wp_link_pages",
      "wp_list_pages",
      "wp_localize_script",
      "wp_nav_menu",
      "wp_parse_args",
      "wp_register_script",
      "wp_register_style",
      "wp_reset_postdata",
      "wp_script_add_data",
      "wp_strip_all_tags",
      "wp_style_add_data",
      "__",
      "_e",
      "_x"
    ]
  end

  @impl true
  def dispatch("add_action", [tag, callback | rest], ctx) when is_binary(tag) do
    case normalize_callback(callback) do
      nil ->
        {:ok, true, ctx}

      cb ->
        accepted_args =
          case Enum.at(rest, 1) do
            n when is_integer(n) and n > 0 -> n
            _ -> 1
          end

        actions = get_global_map(ctx, "_WP_ACTIONS")
        list = Map.get(actions, tag, []) ++ [{cb, accepted_args}]
        {:ok, true, set_global(ctx, "_WP_ACTIONS", Map.put(actions, tag, list))}
    end
  end

  def dispatch("add_action", _args, ctx), do: {:ok, true, ctx}

  def dispatch("do_action", [tag | extra_args], ctx) when is_binary(tag) do
    did = get_global_map(ctx, "_WP_DID_ACTION")
    ctx0 = set_global(ctx, "_WP_DID_ACTION", Map.update(did, tag, 1, &(&1 + 1)))

    actions = get_global_map(ctx0, "_WP_ACTIONS")
    callbacks = Map.get(actions, tag, [])

    ctx1 =
      Enum.reduce(callbacks, ctx0, fn
        {cb, accepted_args}, acc ->
          call_args = Enum.take(extra_args, accepted_args)
          {_res, next_ctx} = invoke_php_callback(cb, call_args, acc, :undefined)
          next_ctx

        cb, acc when is_binary(cb) ->
          {_res, next_ctx} = invoke_php_callback(cb, [], acc, :undefined)
          next_ctx
      end)

    {:ok, :undefined, ctx1}
  end

  def dispatch("do_action", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch("add_theme_support", _args, ctx), do: {:ok, true, ctx}
  def dispatch("current_theme_supports", _args, ctx), do: {:ok, false, ctx}

  def dispatch("did_action", [tag | _], ctx) when is_binary(tag) do
    did = get_global_map(ctx, "_WP_DID_ACTION")
    {:ok, Map.get(did, tag, 0), ctx}
  end

  def dispatch("did_action", _args, ctx), do: {:ok, 0, ctx}
  def dispatch("doing_action", _args, ctx), do: {:ok, false, ctx}
  def dispatch("doing_filter", _args, ctx), do: {:ok, false, ctx}
  def dispatch("remove_action", _args, ctx), do: {:ok, true, ctx}
  def dispatch("remove_filter", _args, ctx), do: {:ok, true, ctx}

  def dispatch("add_filter", [tag, callback | rest], ctx) when is_binary(tag) do
    case normalize_callback(callback) do
      nil ->
        {:ok, true, ctx}

      cb ->
        accepted_args =
          case Enum.at(rest, 1) do
            n when is_integer(n) and n > 0 -> n
            _ -> 1
          end

        filters = get_global_map(ctx, "_WP_FILTERS")
        list = Map.get(filters, tag, []) ++ [{cb, accepted_args}]
        {:ok, true, set_global(ctx, "_WP_FILTERS", Map.put(filters, tag, list))}
    end
  end

  def dispatch("add_filter", _args, ctx), do: {:ok, true, ctx}

  def dispatch("apply_filters", [tag, value | extra_args], ctx) when is_binary(tag) do
    filters = get_global_map(ctx, "_WP_FILTERS")
    callbacks = Map.get(filters, tag, [])

    {final_val, final_ctx} =
      Enum.reduce(callbacks, {value, ctx}, fn {cb, accepted_args}, {cur_val, acc} ->
        call_args = Enum.take([cur_val | extra_args], accepted_args)
        invoke_php_callback(cb, call_args, acc, cur_val)
      end)

    {:ok, final_val, final_ctx}
  end

  def dispatch("apply_filters", [_tag, value | _], ctx), do: {:ok, value, ctx}
  def dispatch("apply_filters", _args, ctx), do: {:ok, true, ctx}

  def dispatch("esc_attr", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_attr__", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_attr_x", [text | _], ctx), do: {:ok, text, ctx}

  def dispatch("esc_attr_e", [text | _], ctx) do
    {:ok, :undefined, write_out(ctx, to_str(text))}
  end

  def dispatch("esc_url_raw", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_js", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_textarea", [text | _], ctx), do: {:ok, text, ctx}

  def dispatch("esc_html", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_html__", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_html_x", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_url", [url | _], ctx), do: {:ok, url, ctx}

  def dispatch("esc_html_e", [text | _], ctx) do
    {:ok, :undefined, write_out(ctx, to_str(text))}
  end

  def dispatch("__", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("_x", [text | _], ctx), do: {:ok, text, ctx}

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

  def dispatch("get_theme_mod", [name | rest], ctx) when is_binary(name) do
    default = List.first(rest, false)
    mods = wp_config_section(ctx, "theme_mods")
    {:ok, Map.get(mods, name, default), ctx}
  end

  def dispatch("get_theme_mod", [_name | rest], ctx) do
    {:ok, List.first(rest, false), ctx}
  end

  def dispatch("get_template_part", [slug | rest], ctx) do
    template = get_global(ctx, "_TEMPLATE")

    path =
      case rest do
        [name | _] when is_binary(name) and name != "" ->
          specific = Wordpress.get_path(template, "#{slug}-#{name}.php")

          if File.regular?(specific),
            do: specific,
            else: Wordpress.get_path(template, "#{slug}.php")

        _ ->
          Wordpress.get_path(template, "#{slug}.php")
      end

    include_php(ctx, path)
  end

  def dispatch("has_custom_logo", _args, ctx), do: {:ok, false, ctx}

  def dispatch("has_nav_menu", [location | _], ctx) when is_binary(location) do
    menus = wp_config_section(ctx, "menus")
    {:ok, php_collection_present?(Map.get(menus, location)), ctx}
  end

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

  def dispatch("get_stylesheet_directory", _args, ctx) do
    dispatch("get_template_directory", [], ctx)
  end

  def dispatch("get_stylesheet_directory_uri", _args, ctx) do
    {:ok, "", ctx}
  end

  def dispatch("get_stylesheet_uri", _args, ctx) do
    {:ok, "/style.css", ctx}
  end

  def dispatch("get_queried_object_id", _args, ctx) do
    {:ok, 1, ctx}
  end

  def dispatch("get_post_types", _args, ctx) do
    arr =
      :pinchpi_array.new()
      |> :pinchpi_array.put("post", "post")
      |> :pinchpi_array.put("page", "page")

    {:ok, arr, ctx}
  end

  def dispatch("get_post_class", args, ctx) do
    base = ["post", "type-post", "status-publish", "format-standard", "hentry"]

    extra =
      case args do
        [cls | _] when is_binary(cls) and cls != "" -> String.split(cls)
        [arr | _] when is_map(arr) -> arr |> php_to_list() |> Enum.map(&to_str/1)
        _ -> []
      end

    res =
      (base ++ extra)
      |> Enum.uniq()
      |> Enum.reduce(:pinchpi_array.new(), &:pinchpi_array.append(&2, &1))

    {:ok, res, ctx}
  end

  def dispatch("get_taxonomies", _args, ctx) do
    {:ok, :pinchpi_array.new(), ctx}
  end

  def dispatch("has_action", [tag | _], ctx) when is_binary(tag) do
    actions = get_global_map(ctx, "_WP_ACTIONS")
    {:ok, Map.get(actions, tag, []) != [], ctx}
  end

  def dispatch("has_action", _args, ctx), do: {:ok, false, ctx}
  def dispatch("has_filter", _args, ctx), do: {:ok, false, ctx}

  def dispatch("get_theme_file_uri", args, ctx) do
    {:ok, first_str(args), ctx}
  end

  def dispatch("get_parent_theme_file_uri", args, ctx) do
    {:ok, first_str(args), ctx}
  end

  def dispatch("get_theme_file_path", args, ctx) do
    {:ok, theme_file_path(ctx, first_str(args)), ctx}
  end

  def dispatch("get_parent_theme_file_path", args, ctx) do
    {:ok, theme_file_path(ctx, first_str(args)), ctx}
  end

  def dispatch("trailingslashit", args, ctx) do
    str = first_str(args)
    {:ok, String.trim_trailing(str, "/") <> "/", ctx}
  end

  def dispatch("untrailingslashit", args, ctx) do
    str = first_str(args)
    {:ok, String.trim_trailing(str, "/"), ctx}
  end

  def dispatch("sanitize_key", args, ctx) do
    key = args |> first_str() |> String.downcase() |> String.replace(~r/[^a-z0-9_\-]/, "")
    {:ok, key, ctx}
  end

  def dispatch("sanitize_html_class", args, ctx) do
    cls = args |> first_str() |> String.replace(~r/[^A-Za-z0-9_\-]/, "")
    {:ok, cls, ctx}
  end

  def dispatch("sanitize_text_field", args, ctx) do
    {:ok, args |> first_str() |> String.trim(), ctx}
  end

  def dispatch("sanitize_title", args, ctx) do
    slug =
      args
      |> first_str()
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9\-]+/, "-")
      |> String.trim("-")

    {:ok, slug, ctx}
  end

  def dispatch("version_compare", [v1, v2 | rest], ctx) do
    cmp = compare_versions(to_str(v1), to_str(v2))

    result =
      case rest do
        [op | _] when is_binary(op) -> eval_version_op(cmp, op)
        _ -> cmp
      end

    {:ok, result, ctx}
  end

  def dispatch("version_compare", _args, ctx), do: {:ok, false, ctx}

  def dispatch("wp_parse_args", [args | rest], ctx) do
    defaults =
      case rest do
        [d | _] -> to_php_pairs(d)
        _ -> []
      end

    parsed = to_php_pairs(args)

    merged =
      Enum.reduce(parsed, defaults, fn {k, v}, acc ->
        if List.keymember?(acc, k, 0) do
          List.keyreplace(acc, k, 0, {k, v})
        else
          acc ++ [{k, v}]
        end
      end)

    arr =
      Enum.reduce(merged, :pinchpi_array.new(), fn {k, v}, acc ->
        :pinchpi_array.put(acc, k, v)
      end)

    {:ok, arr, ctx}
  end

  def dispatch("wp_parse_args", _args, ctx), do: {:ok, :pinchpi_array.new(), ctx}

  def dispatch("wp_installing", _args, ctx), do: {:ok, false, ctx}
  def dispatch("wp_doing_ajax", _args, ctx), do: {:ok, false, ctx}
  def dispatch("wp_doing_cron", _args, ctx), do: {:ok, false, ctx}
  def dispatch("wp_kses", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("wp_kses_data", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("wp_kses_post", [text | _], ctx), do: {:ok, text, ctx}

  def dispatch("wp_strip_all_tags", [text | rest], ctx) do
    remove_breaks = List.first(rest, false) == true

    stripped =
      text
      |> to_str()
      |> String.replace(~r/<(script|style)[^>]*>.*?<\/\1>/si, "")
      |> String.replace(~r/<[^>]*>/, "")

    stripped =
      if remove_breaks do
        stripped |> String.replace(~r/[\r\n\t ]+/, " ") |> String.trim()
      else
        String.trim(stripped)
      end

    {:ok, stripped, ctx}
  end

  def dispatch("wp_strip_all_tags", _args, ctx), do: {:ok, "", ctx}

  def dispatch("wp_json_encode", [data | _], ctx) do
    json = data |> php_to_elixir() |> :json.encode() |> IO.iodata_to_binary()
    {:ok, json, ctx}
  end

  def dispatch("wp_json_encode", _args, ctx), do: {:ok, "null", ctx}

  def dispatch("absint", [val | _], ctx) when is_integer(val), do: {:ok, abs(val), ctx}
  def dispatch("absint", [val | _], ctx) when is_float(val), do: {:ok, abs(trunc(val)), ctx}

  def dispatch("absint", [val | _], ctx) when is_binary(val) do
    case Integer.parse(String.trim(val)) do
      {n, _} -> {:ok, abs(n), ctx}
      :error -> {:ok, 0, ctx}
    end
  end

  def dispatch("absint", _args, ctx), do: {:ok, 0, ctx}
  def dispatch("is_archive", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_author", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_category", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_child_theme", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_customize_preview", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_date", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_404", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_post_type_archive", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_tag", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_tax", _args, ctx), do: {:ok, false, ctx}
  def dispatch("the_custom_header_markup", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch("bloginfo", args, ctx) do
    key = first_str(args)
    {:ok, val, ctx1} = dispatch("get_bloginfo", [key, "display"], ctx)
    {:ok, :undefined, write_out(ctx1, to_str(val))}
  end

  def dispatch("get_bloginfo", args, ctx) do
    key = first_str(args)
    config = php_to_map(get_global(ctx, "_CONFIG"))
    val = resolve_bloginfo(key, config)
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

  def dispatch("wp_head", _args, ctx) do
    {:ok, _, ctx_s} = dispatch("do_action", ["wp_enqueue_scripts"], ctx)
    {:ok, _, ctx0} = dispatch("do_action", ["wp_print_styles"], ctx_s)
    {:ok, title, ctx1} = dispatch("get_the_title", [], ctx0)
    {:ok, blog_name, ctx2} = dispatch("get_bloginfo", ["name"], ctx1)
    parts = Enum.reject([to_str(title), to_str(blog_name)], &(&1 == ""))

    title_html =
      case parts do
        [] -> ""
        _ -> "<title>#{Enum.join(parts, " - ")}</title>\n"
      end

    styles = get_global_list(ctx2, "_WP_STYLES")

    styles_html =
      Enum.map_join(styles, "\n", fn {handle, src, media} ->
        "<link rel=\"stylesheet\" id=\"#{handle}-css\" href=\"#{src}\" media=\"#{media}\" />"
      end)

    inline_styles = get_global_list(ctx2, "_WP_INLINE_STYLES")

    inline_styles_html =
      Enum.map_join(inline_styles, "\n", fn {handle, css} ->
        "<style id=\"#{handle}-inline-css\">\n#{css}\n</style>"
      end)

    head_scripts =
      ctx2
      |> get_global_list("_WP_SCRIPTS")
      |> Enum.reject(fn {_handle, _src, in_footer} -> in_footer end)
      |> Enum.map_join("\n", fn {handle, src, _in_footer} ->
        "<script id=\"#{handle}-js\" src=\"#{src}\"></script>"
      end)

    out =
      [title_html, styles_html, inline_styles_html, head_scripts]
      |> Enum.reject(&(&1 == ""))
      |> Enum.join("\n")

    out = if out == "", do: "", else: out <> "\n"
    {:ok, :undefined, write_out(ctx2, out)}
  end

  def dispatch("wp_body_open", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch("wp_footer", _args, ctx) do
    footer_scripts =
      ctx
      |> get_global_list("_WP_SCRIPTS")
      |> Enum.filter(fn {_handle, _src, in_footer} -> in_footer end)
      |> Enum.map_join("\n", fn {handle, src, _in_footer} ->
        "<script id=\"#{handle}-js\" src=\"#{src}\"></script>"
      end)

    inline_scripts =
      ctx
      |> get_global_list("_WP_INLINE_SCRIPTS")
      |> Enum.map_join("\n", fn {handle, js} ->
        "<script id=\"#{handle}-js-after\">\n#{js}\n</script>"
      end)

    out =
      [footer_scripts, inline_scripts]
      |> Enum.reject(&(&1 == ""))
      |> Enum.join("\n")

    out = if out == "", do: "", else: out <> "\n"
    {:ok, :undefined, write_out(ctx, out)}
  end

  def dispatch("wp_enqueue_style", [handle | rest], ctx) when is_binary(handle) do
    src = Enum.at(rest, 0, "")
    deps = Enum.at(rest, 1, [])
    media = Enum.at(rest, 3, "all") |> to_str()
    media = if media == "", do: "all", else: media

    reg = get_global_map(ctx, "_WP_REG_STYLES")
    ctx_deps = enqueue_style_deps(ctx, deps, reg)

    ctx1 =
      cond do
        is_binary(src) and src != "" ->
          enqueue_style_entry(ctx_deps, handle, src, media)

        Map.has_key?(reg, handle) ->
          {reg_src, reg_media} = Map.get(reg, handle)
          enqueue_style_entry(ctx_deps, handle, reg_src, reg_media)

        true ->
          ctx_deps
      end

    {:ok, :undefined, ctx1}
  end

  def dispatch("wp_enqueue_style", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch("wp_register_style", [handle | rest], ctx) when is_binary(handle) do
    src = Enum.at(rest, 0, "")
    media = Enum.at(rest, 3, "all") |> to_str()
    media = if media == "", do: "all", else: media

    ctx1 =
      if is_binary(src) and src != "" do
        reg = get_global_map(ctx, "_WP_REG_STYLES")
        set_global(ctx, "_WP_REG_STYLES", Map.put(reg, handle, {src, media}))
      else
        ctx
      end

    {:ok, true, ctx1}
  end

  def dispatch("wp_register_style", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_style_add_data", _args, ctx), do: {:ok, true, ctx}

  def dispatch("wp_add_inline_style", [handle, data | _], ctx) when is_binary(handle) do
    css = to_str(data)

    ctx1 =
      if css != "" do
        styles = get_global_list(ctx, "_WP_INLINE_STYLES")
        set_global(ctx, "_WP_INLINE_STYLES", styles ++ [{handle, css}])
      else
        ctx
      end

    {:ok, true, ctx1}
  end

  def dispatch("wp_add_inline_style", _args, ctx), do: {:ok, false, ctx}

  def dispatch("wp_enqueue_script", [handle | rest], ctx) when is_binary(handle) do
    src = Enum.at(rest, 0, "")
    footer_arg = Enum.at(rest, 3, false)

    in_footer =
      cond do
        is_boolean(footer_arg) ->
          footer_arg

        is_map(footer_arg) ->
          Map.get(php_to_map(footer_arg), "in_footer", false) == true

        true ->
          false
      end

    ctx1 =
      if is_binary(src) and src != "" do
        enqueue_script_entry(ctx, handle, src, in_footer)
      else
        ctx
      end

    {:ok, :undefined, ctx1}
  end

  def dispatch("wp_enqueue_script", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("wp_register_script", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_script_add_data", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_localize_script", _args, ctx), do: {:ok, true, ctx}

  def dispatch("wp_add_inline_script", [handle, data | _], ctx) when is_binary(handle) do
    js = to_str(data)

    ctx1 =
      if js != "" do
        scripts = get_global_list(ctx, "_WP_INLINE_SCRIPTS")
        set_global(ctx, "_WP_INLINE_SCRIPTS", scripts ++ [{handle, js}])
      else
        ctx
      end

    {:ok, true, ctx1}
  end

  def dispatch("wp_add_inline_script", _args, ctx), do: {:ok, false, ctx}

  def dispatch("wp_get_theme", _args, ctx) do
    node = %{
      __struct__: :"Elixir.PinchPi.AST.NewExpr",
      class: "WP_Theme",
      args: [],
      line: 0
    }

    {obj, ctx1} = :pinchpi_eval.eval_expr(node, ctx)
    {:ok, obj, ctx1}
  end

  def dispatch("get_option", [opt | rest], ctx) when is_binary(opt) do
    default = List.first(rest, false)
    options = wp_config_section(ctx, "options")
    {:ok, Map.get(options, opt, default), ctx}
  end

  def dispatch("get_option", [_opt | rest], ctx) do
    {:ok, List.first(rest, false), ctx}
  end

  def dispatch("setup_postdata", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_reset_postdata", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("get_the_category", _args, ctx), do: {:ok, :pinchpi_array.new(), ctx}
  def dispatch("the_category", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("the_tags", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("get_previous_post", _args, ctx), do: {:ok, false, ctx}
  def dispatch("get_next_post", _args, ctx), do: {:ok, false, ctx}

  def dispatch("get_header_image", _args, ctx), do: {:ok, false, ctx}
  def dispatch("get_search_form", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("get_post_meta", _args, ctx), do: {:ok, "", ctx}
  def dispatch("wp_get_attachment_image_url", _args, ctx), do: {:ok, "", ctx}
  def dispatch("wp_list_pages", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("comments_popup_link", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("current_user_can", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_page", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_page_template", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_search", _args, ctx), do: {:ok, false, ctx}

  def dispatch("the_permalink", args, ctx) do
    {:ok, url, ctx1} = dispatch("get_permalink", args, ctx)
    {:ok, :undefined, write_out(ctx1, to_str(url))}
  end

  def dispatch("the_time", args, ctx) do
    {:ok, dt, ctx1} = dispatch("get_the_date", args, ctx)
    {:ok, :undefined, write_out(ctx1, to_str(dt))}
  end

  def dispatch("the_author_posts_link", _args, ctx) do
    {:ok, author, ctx1} = dispatch("get_the_author", [], ctx)
    {:ok, :undefined, write_out(ctx1, "<a href=\"#\" rel=\"author\">#{to_str(author)}</a>")}
  end

  def dispatch("wp_is_json_request", _args, ctx), do: {:ok, false, ctx}

  def dispatch("is_admin", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_rtl", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_attachment", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_front_page", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_home", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_paged", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_single", _args, ctx), do: {:ok, true, ctx}
  def dispatch("is_singular", ["attachment" | _], ctx), do: {:ok, false, ctx}
  def dispatch("is_singular", _args, ctx), do: {:ok, true, ctx}

  def dispatch("is_active_sidebar", [id | _], ctx) when is_binary(id) do
    sidebars = wp_config_section(ctx, "sidebars")
    {:ok, php_collection_present?(Map.get(sidebars, id)), ctx}
  end

  def dispatch("is_active_sidebar", _args, ctx), do: {:ok, false, ctx}

  def dispatch("dynamic_sidebar", [id | _], ctx) when is_binary(id) do
    sidebars = wp_config_section(ctx, "sidebars")

    case Map.get(sidebars, id) do
      nil ->
        {:ok, false, ctx}

      widgets ->
        items = php_to_list(widgets)

        if items == [] do
          {:ok, false, ctx}
        else
          html = Enum.map_join(items, "\n", &render_sidebar_widget/1)
          {:ok, true, write_out(ctx, html)}
        end
    end
  end

  def dispatch("dynamic_sidebar", _args, ctx), do: {:ok, false, ctx}
  def dispatch("comments_open", _args, ctx), do: {:ok, false, ctx}
  def dispatch("get_comments_number", _args, ctx), do: {:ok, 0, ctx}
  def dispatch("comments_template", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("has_post_thumbnail", _args, ctx), do: {:ok, false, ctx}
  def dispatch("has_category", _args, ctx), do: {:ok, false, ctx}
  def dispatch("has_tag", _args, ctx), do: {:ok, false, ctx}
  def dispatch("is_sticky", _args, ctx), do: {:ok, false, ctx}
  def dispatch("get_post_format", _args, ctx), do: {:ok, false, ctx}
  def dispatch("post_password_required", _args, ctx), do: {:ok, false, ctx}

  def dispatch("post_type_supports", [_type, feature | _], ctx) do
    {:ok, feature in ["title", "editor", "author"], ctx}
  end

  def dispatch("post_type_supports", _args, ctx), do: {:ok, false, ctx}
  def dispatch("get_post_type", _args, ctx), do: {:ok, "post", ctx}

  def dispatch("get_permalink", _args, ctx) do
    post = get_current_post(ctx)
    {:ok, to_str(post["uri"] || "/"), ctx}
  end

  def dispatch("get_the_modified_date", args, ctx), do: dispatch("get_the_date", args, ctx)
  def dispatch("get_the_modified_time", args, ctx), do: dispatch("get_the_date", args, ctx)

  def dispatch("get_the_date", args, ctx) do
    post = get_current_post(ctx)
    format = first_str(args)

    date_str =
      case post["date"] do
        d when is_binary(d) and d != "" -> d
        _ -> Date.utc_today() |> Date.to_iso8601()
      end

    formatted =
      if format == "Y-m-d\\TH:i:sP" do
        "#{date_str}T00:00:00+00:00"
      else
        date_str
      end

    {:ok, formatted, ctx}
  end

  def dispatch("get_the_author", _args, ctx) do
    post = get_current_post(ctx)
    config = php_to_map(get_global(ctx, "_CONFIG"))
    blog = php_to_map(config["blog"])
    author = post["author"] || blog["author"] || "Lambdapad"
    {:ok, to_str(author), ctx}
  end

  def dispatch("get_the_author_meta", args, ctx) do
    field = first_str(args)

    case field do
      "ID" -> {:ok, 1, ctx}
      "description" -> {:ok, "", ctx}
      "display_name" -> dispatch("get_the_author", [], ctx)
      _ -> {:ok, "", ctx}
    end
  end

  def dispatch("get_author_posts_url", _args, ctx), do: {:ok, "#", ctx}
  def dispatch("get_edit_post_link", _args, ctx), do: {:ok, "", ctx}
  def dispatch("edit_post_link", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("wp_link_pages", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch("wp_nav_menu", args, ctx) do
    opts =
      case args do
        [first | _] -> php_to_map(first)
        _ -> %{}
      end

    items = nav_menu_items(ctx, to_str(Map.get(opts, "theme_location", "")))

    if items == [] do
      {:ok, :undefined, ctx}
    else
      html = build_nav_menu_html(items, opts)

      if Map.get(opts, "echo", true) != false,
        do: {:ok, :undefined, write_out(ctx, html)},
        else: {:ok, html, ctx}
    end
  end

  def dispatch("the_custom_logo", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("the_post_navigation", _args, ctx), do: {:ok, :undefined, ctx}

  def dispatch("home_url", args, ctx) do
    {:ok, base, ctx1} = dispatch("get_bloginfo", ["url"], ctx)
    base_str = if base == :undefined, do: "", else: to_str(base)
    path = first_str(args)
    {:ok, base_str <> path, ctx1}
  end

  def dispatch("have_posts", _args, ctx) do
    posts = get_loop_posts(ctx)
    idx = get_loop_index(ctx)
    {:ok, idx < length(posts), ctx}
  end

  def dispatch("the_post", _args, ctx) do
    posts = get_loop_posts(ctx)
    idx = get_loop_index(ctx)
    post = Enum.at(posts, idx, :undefined)
    ctx1 = set_global(ctx, "_WP_CURRENT_POST", post)
    ctx2 = set_global(ctx1, "_WP_POST_INDEX", idx + 1)

    ctx3 =
      try do
        node = %{__struct__: :"Elixir.PinchPi.AST.NewExpr", class: "WP_Post", args: [], line: 0}
        {wp_post, c} = :pinchpi_eval.eval_expr(node, ctx2)
        set_global(c, "post", wp_post)
      rescue
        _ -> ctx2
      catch
        _, _ -> ctx2
      end

    {:ok, :undefined, ctx3}
  end

  def dispatch("get_the_id", _args, ctx) do
    post = get_current_post(ctx)
    id = post["id"] || post["slug"] || 1
    {:ok, id, ctx}
  end

  def dispatch("the_id", args, ctx) do
    {:ok, id, ctx1} = dispatch("get_the_id", args, ctx)
    {:ok, :undefined, write_out(ctx1, to_str(id))}
  end

  def dispatch("post_class", _args, ctx) do
    {:ok, :undefined,
     write_out(ctx, "class=\"post type-post status-publish format-standard hentry\"")}
  end

  def dispatch("get_the_title", _args, ctx) do
    post = get_current_post(ctx)
    title = post["title"] || post["msg"] || ""
    {:ok, to_str(title), ctx}
  end

  def dispatch("the_title", args, ctx) do
    before_str = Enum.at(args, 0, "") |> to_str()
    after_str = Enum.at(args, 1, "") |> to_str()
    display = Enum.at(args, 2, true)
    {:ok, title, ctx1} = dispatch("get_the_title", [], ctx)
    out = if title == "", do: "", else: before_str <> title <> after_str

    if display do
      {:ok, :undefined, write_out(ctx1, out)}
    else
      {:ok, out, ctx1}
    end
  end

  def dispatch("get_the_content", _args, ctx) do
    post = get_current_post(ctx)
    {:ok, to_str(post["content"] || ""), ctx}
  end

  def dispatch("the_content", _args, ctx) do
    {:ok, content, ctx1} = dispatch("get_the_content", [], ctx)
    {:ok, :undefined, write_out(ctx1, content)}
  end

  def dispatch("the_excerpt", _args, ctx) do
    post = get_current_post(ctx)
    excerpt = post["excerpt_html"] || post["excerpt"] || ""
    {:ok, :undefined, write_out(ctx, to_str(excerpt))}
  end

  def dispatch(_name, _args, _ctx), do: :error

  defp get_global(ctx, name) do
    case :pinchpi_context.find_var(ctx, {:global, name}) do
      {:ok, val} -> val
      :error -> :undefined
    end
  end

  defp enqueue_style_entry(ctx, handle, src, media) do
    styles = get_global_list(ctx, "_WP_STYLES")

    if Enum.any?(styles, fn {h, _, _} -> h == handle end) do
      ctx
    else
      set_global(ctx, "_WP_STYLES", styles ++ [{handle, src, media}])
    end
  end

  defp get_global_map(ctx, name) do
    case get_global(ctx, name) do
      m when is_map(m) -> m
      _ -> %{}
    end
  end

  defp get_global_list(ctx, name) do
    case get_global(ctx, name) do
      l when is_list(l) -> l
      _ -> []
    end
  end

  defp set_global(ctx, name, val) do
    :pinchpi_context.set_var(ctx, {:global, name}, val)
  end

  defp get_loop_posts(ctx) do
    blog = php_to_map(get_global(ctx, "_BLOG"))

    cond do
      is_map(blog["posts"]) or
          match?(%{__struct__: :"Elixir.PinchPi.Runtime.Array"}, blog["posts"]) ->
        :pinchpi_array.values(blog["posts"])

      blog["page"] != nil and blog["page"] != :undefined ->
        [blog["page"]]

      blog["post"] != nil and blog["post"] != :undefined ->
        [blog["post"]]

      true ->
        []
    end
  end

  defp get_loop_index(ctx) do
    case get_global(ctx, "_WP_POST_INDEX") do
      i when is_integer(i) -> i
      _ -> 0
    end
  end

  defp get_current_post(ctx) do
    case get_global(ctx, "_WP_CURRENT_POST") do
      :undefined ->
        case get_loop_posts(ctx) do
          [first | _] -> php_to_map(first)
          [] -> %{}
        end

      post ->
        php_to_map(post)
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

  defp php_to_elixir(%{__struct__: :"Elixir.PinchPi.Runtime.Array"} = arr) do
    pairs = :pinchpi_array.to_list(arr)

    if list_indices?(pairs) do
      Enum.map(pairs, fn {_k, v} -> php_to_elixir(v) end)
    else
      Map.new(pairs, fn {k, v} -> {to_string(k), php_to_elixir(v)} end)
    end
  end

  defp php_to_elixir(:undefined), do: nil
  defp php_to_elixir(v) when is_boolean(v) or is_number(v) or is_binary(v), do: v
  defp php_to_elixir(v) when is_atom(v), do: Atom.to_string(v)
  defp php_to_elixir(v), do: to_string(v)

  defp list_indices?([]), do: true

  defp list_indices?(pairs) do
    pairs
    |> Enum.with_index()
    |> Enum.all?(fn {{k, _v}, idx} -> k == idx end)
  end

  defp to_php_pairs(%{__struct__: :"Elixir.PinchPi.Runtime.Array"} = arr) do
    :pinchpi_array.to_list(arr)
  end

  defp to_php_pairs(s) when is_binary(s) do
    s |> URI.decode_query() |> Map.to_list()
  end

  defp to_php_pairs(m) when is_map(m), do: Map.to_list(m)
  defp to_php_pairs(_), do: []

  defp compare_versions(v1, v2) do
    p1 = parse_version_parts(v1)
    p2 = parse_version_parts(v2)
    max_len = max(length(p1), length(p2))
    p1_pad = p1 ++ List.duplicate(0, max_len - length(p1))
    p2_pad = p2 ++ List.duplicate(0, max_len - length(p2))

    cond do
      p1_pad < p2_pad -> -1
      p1_pad > p2_pad -> 1
      true -> 0
    end
  end

  defp parse_version_parts(v) do
    v
    |> String.split(~r/[.\-+_]/, trim: true)
    |> Enum.map(fn seg ->
      case Integer.parse(seg) do
        {n, ""} -> n
        _ -> 0
      end
    end)
  end

  defp eval_version_op(cmp, op) when op in ["<", "lt"], do: cmp == -1
  defp eval_version_op(cmp, op) when op in ["<=", "le"], do: cmp <= 0
  defp eval_version_op(cmp, op) when op in [">", "gt"], do: cmp == 1
  defp eval_version_op(cmp, op) when op in [">=", "ge"], do: cmp >= 0
  defp eval_version_op(cmp, op) when op in ["==", "=", "eq"], do: cmp == 0
  defp eval_version_op(cmp, op) when op in ["!=", "<>", "ne"], do: cmp != 0
  defp eval_version_op(_cmp, _op), do: false

  defp theme_file_path(ctx, relative) do
    dir =
      ctx
      |> get_global("_TEMPLATE")
      |> to_str()
      |> Path.dirname()

    case String.trim_leading(relative, "/") do
      "" -> dir
      rel -> Path.join(dir, rel)
    end
  end

  defp wp_config_section(ctx, section) do
    ctx
    |> get_global("_CONFIG")
    |> php_to_map()
    |> Map.get("wordpress")
    |> php_to_map()
    |> Map.get(section)
    |> php_to_map()
  end

  defp php_to_list(%{__struct__: :"Elixir.PinchPi.Runtime.Array"} = arr) do
    :pinchpi_array.values(arr)
  end

  defp php_to_list(list) when is_list(list), do: list
  defp php_to_list(_), do: []

  defp php_collection_present?(val), do: php_to_list(val) != []

  defp render_sidebar_widget(widget) when is_binary(widget), do: widget

  defp render_sidebar_widget(widget) do
    m = php_to_map(widget)
    title = to_str(Map.get(m, "title", ""))
    html = to_str(Map.get(m, "html", ""))
    title_html = if title == "", do: "", else: ~s(<h2 class="widget-title">#{title}</h2>)
    ~s(<section class="widget">#{title_html}#{html}</section>)
  end

  defp normalize_callback(cb) when is_binary(cb) and cb != "", do: cb

  defp normalize_callback(%{__struct__: :"Elixir.PinchPi.Runtime.Array"} = arr) do
    case :pinchpi_array.values(arr) do
      [target, method | _] when is_binary(method) and method != "" ->
        cond do
          is_map(target) -> {:method, target, method}
          is_binary(target) and target != "" -> {:static, target, method}
          true -> nil
        end

      _ ->
        nil
    end
  end

  defp normalize_callback(_), do: nil

  defp invoke_php_callback(cb, call_args, ctx, fallback_val) do
    {ctx_with_args, arg_nodes} =
      call_args
      |> Enum.with_index()
      |> Enum.reduce({ctx, []}, fn {arg_val, idx}, {c, nodes} ->
        var_name = "__wp_farg_#{idx}"
        node = %{__struct__: :"Elixir.PinchPi.AST.Variable", name: var_name, line: 0}
        {:pinchpi_context.set_var(c, var_name, arg_val), nodes ++ [node]}
      end)

    {ctx_ready, call_node} =
      case cb do
        fn_name when is_binary(fn_name) ->
          {ctx_with_args,
           %{__struct__: :"Elixir.PinchPi.AST.Call", name: fn_name, args: arg_nodes, line: 0}}

        {:method, obj, method} ->
          target_var = %{__struct__: :"Elixir.PinchPi.AST.Variable", name: "__wp_cb_obj", line: 0}
          c1 = :pinchpi_context.set_var(ctx_with_args, "__wp_cb_obj", obj)

          {c1,
           %{
             __struct__: :"Elixir.PinchPi.AST.MethodCall",
             target: target_var,
             method: method,
             args: arg_nodes,
             nullsafe: false,
             line: 0
           }}

        {:static, class_name, method} ->
          {ctx_with_args,
           %{
             __struct__: :"Elixir.PinchPi.AST.StaticCall",
             class: class_name,
             method: method,
             args: arg_nodes,
             line: 0
           }}
      end

    try do
      :pinchpi_eval.eval_expr(call_node, ctx_ready)
    rescue
      _ -> {fallback_val, ctx}
    catch
      _, _ -> {fallback_val, ctx}
    end
  end

  defp resolve_bloginfo(key, config) do
    wordpress = php_to_map(config["wordpress"])
    blog = php_to_map(config["blog"])
    lambdapad = php_to_map(config["lambdapad"])
    bloginfo_value(key, wordpress, blog, lambdapad)
  end

  defp bloginfo_value(k, wp, blog, _lp) when k in ["", "name", "title"],
    do: wp["name"] || blog["name"] || :undefined

  defp bloginfo_value("description", wp, blog, _lp),
    do: wp["description"] || blog["description"] || :undefined

  defp bloginfo_value("html_type", wp, _blog, _lp), do: wp["html_type"] || "text/html"
  defp bloginfo_value("url", wp, blog, _lp), do: wp["home_url"] || blog["url"] || :undefined
  defp bloginfo_value("wpurl", wp, blog, _lp), do: wp["site_url"] || blog["url"] || :undefined
  defp bloginfo_value("charset", wp, _blog, _lp), do: wp["charset"] || "UTF-8"
  defp bloginfo_value("version", _wp, _blog, lp), do: lp["vsn"]
  defp bloginfo_value(other, wp, _blog, _lp), do: wp[other] || :undefined

  defp enqueue_style_deps(ctx, deps, reg) when is_map(deps) do
    deps
    |> :pinchpi_array.values()
    |> Enum.reduce(ctx, fn dep, acc ->
      enqueue_registered_dep(acc, dep, Map.get(reg, dep))
    end)
  end

  defp enqueue_style_deps(ctx, _deps, _reg), do: ctx

  defp enqueue_registered_dep(ctx, dep, {dep_src, dep_media}) do
    enqueue_style_entry(ctx, dep, dep_src, dep_media)
  end

  defp enqueue_registered_dep(ctx, _dep, nil), do: ctx

  defp enqueue_script_entry(ctx, handle, src, in_footer) do
    scripts = get_global_list(ctx, "_WP_SCRIPTS")

    if Enum.any?(scripts, fn {h, _, _} -> h == handle end) do
      ctx
    else
      set_global(ctx, "_WP_SCRIPTS", scripts ++ [{handle, src, in_footer}])
    end
  end

  defp nav_menu_items(ctx, location) do
    menus = wp_config_section(ctx, "menus")

    cond do
      location != "" -> php_to_list(Map.get(menus, location))
      map_size(menus) > 0 -> menus |> Map.values() |> List.first() |> php_to_list()
      true -> []
    end
  end

  defp build_nav_menu_html(items, opts) do
    menu_class = to_str(Map.get(opts, "menu_class", "menu"))
    menu_id = to_str(Map.get(opts, "menu_id", ""))
    ul_id = if menu_id == "", do: "", else: ~s( id="#{menu_id}")
    ul_cls = if menu_class == "", do: "", else: ~s( class="#{menu_class}")

    lis =
      Enum.map_join(items, "\n", fn item ->
        m = php_to_map(item)
        title = to_str(Map.get(m, "title", ""))
        url = to_str(Map.get(m, "url", "#"))
        ~s(<li class="menu-item"><a href="#{url}">#{title}</a></li>)
      end)

    ul = "<ul#{ul_id}#{ul_cls}>\n#{lis}\n</ul>"
    wrap_nav_menu(ul, Map.get(opts, "container", "div"), opts)
  end

  defp wrap_nav_menu(ul, tag, opts) when is_binary(tag) and tag != "" do
    container_id = to_str(Map.get(opts, "container_id", ""))
    container_class = to_str(Map.get(opts, "container_class", ""))
    c_id = if container_id == "", do: "", else: ~s( id="#{container_id}")
    c_cls = if container_class == "", do: "", else: ~s( class="#{container_class}")
    "<#{tag}#{c_id}#{c_cls}>#{ul}</#{tag}>"
  end

  defp wrap_nav_menu(ul, _container, _opts), do: ul
end
