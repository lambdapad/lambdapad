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
      "comments_open",
      "comments_popup_link",
      "comments_template",
      "current_user_can",
      "do_action",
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
      "esc_url",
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
      "get_permalink",
      "get_post_format",
      "get_post_meta",
      "get_post_type",
      "get_previous_post",
      "get_search_form",
      "get_sidebar",
      "get_template_directory",
      "get_template_directory_uri",
      "get_template_part",
      "get_the_author",
      "get_the_author_meta",
      "get_the_category",
      "get_the_content",
      "get_the_date",
      "get_the_id",
      "get_the_title",
      "get_theme_file_uri",
      "get_theme_mod",
      "has_category",
      "has_custom_logo",
      "has_nav_menu",
      "has_post_thumbnail",
      "has_tag",
      "have_posts",
      "home_url",
      "is_active_sidebar",
      "is_admin",
      "is_attachment",
      "is_front_page",
      "is_home",
      "is_page",
      "is_page_template",
      "is_paged",
      "is_rtl",
      "is_search",
      "is_single",
      "is_singular",
      "is_sticky",
      "language_attributes",
      "post_class",
      "post_password_required",
      "post_type_supports",
      "setup_postdata",
      "the_id",
      "the_author_posts_link",
      "the_category",
      "the_content",
      "the_custom_logo",
      "the_excerpt",
      "the_permalink",
      "the_post",
      "the_post_navigation",
      "the_tags",
      "the_time",
      "the_title",
      "wp_add_inline_script",
      "wp_add_inline_style",
      "wp_body_open",
      "wp_enqueue_script",
      "wp_enqueue_style",
      "wp_footer",
      "wp_get_attachment_image_url",
      "wp_get_theme",
      "wp_head",
      "wp_is_json_request",
      "wp_link_pages",
      "wp_list_pages",
      "wp_localize_script",
      "wp_nav_menu",
      "wp_register_script",
      "wp_register_style",
      "wp_reset_postdata",
      "wp_script_add_data",
      "wp_style_add_data",
      "__",
      "_e",
      "_x"
    ]
  end

  @impl true
  def dispatch("add_action", [tag, callback | _], ctx) when is_binary(tag) and is_binary(callback) do
    actions = get_global_map(ctx, "_WP_ACTIONS")
    list = Map.get(actions, tag, []) ++ [callback]
    {:ok, true, set_global(ctx, "_WP_ACTIONS", Map.put(actions, tag, list))}
  end

  def dispatch("add_action", _args, ctx), do: {:ok, true, ctx}

  def dispatch("do_action", [tag | _], ctx) when is_binary(tag) do
    actions = get_global_map(ctx, "_WP_ACTIONS")
    callbacks = Map.get(actions, tag, [])

    ctx1 =
      Enum.reduce(callbacks, ctx, fn cb, acc ->
        node = %{__struct__: :"Elixir.PinchPi.AST.Call", name: cb, args: [], line: 0}

        try do
          {_res, next_ctx} = :pinchpi_eval.eval_expr(node, acc)
          next_ctx
        rescue
          _ -> acc
        catch
          _, _ -> acc
        end
      end)

    {:ok, :undefined, ctx1}
  end

  def dispatch("do_action", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("add_filter", _args, ctx), do: {:ok, true, ctx}

  def dispatch("apply_filters", [_tag, value | _], ctx), do: {:ok, value, ctx}
  def dispatch("apply_filters", _args, ctx), do: {:ok, true, ctx}

  def dispatch("esc_attr", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_attr__", [text | _], ctx), do: {:ok, text, ctx}
  def dispatch("esc_attr_x", [text | _], ctx), do: {:ok, text, ctx}

  def dispatch("esc_attr_e", [text | _], ctx) do
    {:ok, :undefined, write_out(ctx, to_str(text))}
  end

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

  def dispatch("get_theme_mod", [_name | rest], ctx) do
    default = List.first(rest, false)
    {:ok, default, ctx}
  end

  def dispatch("get_template_part", [slug | rest], ctx) do
    template = get_global(ctx, "_TEMPLATE")

    path =
      case rest do
        [name | _] when is_binary(name) and name != "" ->
          specific = Wordpress.get_path(template, "#{slug}-#{name}.php")
          if File.regular?(specific), do: specific, else: Wordpress.get_path(template, "#{slug}.php")

        _ ->
          Wordpress.get_path(template, "#{slug}.php")
      end

    include_php(ctx, path)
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

  def dispatch("get_theme_file_uri", args, ctx) do
    {:ok, first_str(args), ctx}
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
        "title" -> wordpress["name"] || blog["name"] || :undefined
        "description" -> wordpress["description"] || blog["description"] || :undefined
        "html_type" -> wordpress["html_type"] || "text/html"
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

    head_scripts =
      ctx2
      |> get_global_list("_WP_SCRIPTS")
      |> Enum.reject(fn {_handle, _src, in_footer} -> in_footer end)
      |> Enum.map_join("\n", fn {handle, src, _in_footer} ->
        "<script id=\"#{handle}-js\" src=\"#{src}\"></script>"
      end)

    out =
      [title_html, styles_html, head_scripts]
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

    out = if footer_scripts == "", do: "", else: footer_scripts <> "\n"
    {:ok, :undefined, write_out(ctx, out)}
  end

  def dispatch("wp_enqueue_style", [handle | rest], ctx) when is_binary(handle) do
    src = Enum.at(rest, 0, "")
    deps = Enum.at(rest, 1, [])
    media = Enum.at(rest, 3, "all") |> to_str()
    media = if media == "", do: "all", else: media

    reg = get_global_map(ctx, "_WP_REG_STYLES")

    ctx_deps =
      if is_map(deps) do
        deps
        |> :pinchpi_array.values()
        |> Enum.reduce(ctx, fn dep, acc ->
          case Map.get(reg, dep) do
            {dep_src, dep_media} -> enqueue_style_entry(acc, dep, dep_src, dep_media)
            nil -> acc
          end
        end)
      else
        ctx
      end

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
  def dispatch("wp_add_inline_style", _args, ctx), do: {:ok, true, ctx}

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
        scripts = get_global_list(ctx, "_WP_SCRIPTS")
        entry = {handle, src, in_footer}

        if Enum.any?(scripts, fn {h, _, _} -> h == handle end) do
          ctx
        else
          set_global(ctx, "_WP_SCRIPTS", scripts ++ [entry])
        end
      else
        ctx
      end

    {:ok, :undefined, ctx1}
  end

  def dispatch("wp_enqueue_script", _args, ctx), do: {:ok, :undefined, ctx}
  def dispatch("wp_register_script", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_script_add_data", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_localize_script", _args, ctx), do: {:ok, true, ctx}
  def dispatch("wp_add_inline_script", _args, ctx), do: {:ok, true, ctx}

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
  def dispatch("is_active_sidebar", _args, ctx), do: {:ok, false, ctx}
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
  def dispatch("wp_nav_menu", _args, ctx), do: {:ok, :undefined, ctx}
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
    {:ok, :undefined, write_out(ctx, "class=\"post type-post status-publish format-standard hentry\"")}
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
      is_map(blog["posts"]) or match?(%{__struct__: :"Elixir.PinchPi.Runtime.Array"}, blog["posts"]) ->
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
end
