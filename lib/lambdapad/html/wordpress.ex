defmodule Lambdapad.Html.Wordpress do
  @moduledoc """
  WordPress PHP theme rendering backend using PinchPi.
  """

  @behaviour Lambdapad.Html

  @wp_version "6.0"

  @doc false
  @impl Lambdapad.Html
  def init(type, name, template, workdir) when is_binary(name) and is_binary(template) do
    state = init(name, template, workdir)
    mod_name = Module.concat([__MODULE__, Rendered, "#{type}_#{name}"])

    ast =
      quote do
        def render(vars, config) do
          {:ok, Lambdapad.Html.Wordpress.render(vars, unquote(Macro.escape(state)), config)}
        end
      end

    {:module, mod, _bin, _term} =
      Module.create(mod_name, ast, file: __ENV__.file, line: __ENV__.line)

    mod
  end

  @doc false
  def init(name, template, workdir) when is_binary(name) and is_binary(template) do
    filepath = Path.join([workdir, "templates", template])

    %{
      code: File.read!(filepath),
      template: filepath,
      workdir: workdir
    }
  end

  @doc false
  def get_path(filename, php_file) do
    filename
    |> Path.dirname()
    |> Path.join(php_file)
  end

  @doc false
  def render(vars, %{template: filename, code: code}, config) do
    theme_dir = Path.dirname(filename)
    functions = get_path(filename, "functions.php")
    copy_theme_assets(theme_dir, config)

    theme_shim = """
    <?php
    if (!defined('ABSPATH')) {
      define('ABSPATH', #{inspect(theme_dir <> "/")});
    }
    if (!defined('SCRIPT_DEBUG')) {
      define('SCRIPT_DEBUG', false);
    }
    if (!class_exists('WP_Theme')) {
      class WP_Theme {
        public function get($header) { return '1.0'; }
      }
    }
    if (!class_exists('WP_Post')) {
      class WP_Post {
        public $ID = 1;
        public $post_title = '';
        public $post_content = '';
        public $post_type = 'post';
      }
    }
    if (!class_exists('WP_REST_Controller')) {
      class WP_REST_Controller {
        protected $namespace = '';
        protected $rest_base = '';
        public function register_routes() {}
      }
    }
    if (!class_exists('Walker')) {
      class Walker {
        public function walk($elements, $max_depth, ...$args) { return ''; }
      }
    }
    if (!class_exists('Walker_Page')) {
      class Walker_Page extends Walker {}
    }
    if (!class_exists('Walker_Nav_Menu')) {
      class Walker_Nav_Menu extends Walker {}
    }
    ?>
    """

    entry_code =
      if File.regular?(functions) do
        theme_shim <> "<?php\ninclude #{inspect(functions)};\n?>\n" <> code
      else
        theme_shim <> code
      end

    opts = %{
      extensions: [Lambdapad.Html.Wordpress.Theme],
      include_paths: [Path.join(theme_dir, "**")],
      file: filename,
      cwd: theme_dir,
      display_errors: :stderr,
      code_cache: :pinchpi.default_cache(),
      timeout: 60_000,
      globals: %{
        "_BLOG" => to_php(vars),
        "_CONFIG" => to_php(config),
        "_TEMPLATE" => filename,
        "wp_version" => @wp_version
      }
    }

    case :pinchpi.eval_io(entry_code, opts) do
      {:ok, html, stderr, _ret} ->
        report_stderr(stderr, filename)
        html

      {:error, reason} ->
        raise "WordPress template error in #{filename}: #{inspect(reason)}"
    end
  end

  defp report_stderr("", _filename), do: :ok

  defp report_stderr(stderr, filename) when is_binary(stderr) do
    stderr
    |> String.split("\n", trim: true)
    |> Enum.each(fn line ->
      Lambdapad.Cli.print_error(line)
    end)

    if String.contains?(stderr, "Fatal error:") do
      raise "WordPress template fatal error in #{filename}: #{String.trim(stderr)}"
    end

    :ok
  end

  defp to_php(nil), do: :undefined
  defp to_php(v) when is_boolean(v) or is_number(v) or is_binary(v), do: v
  defp to_php(v) when is_atom(v), do: Atom.to_string(v)

  defp to_php(v) when is_map(v) do
    Enum.reduce(v, :pinchpi_array.new(), fn {k, val}, acc ->
      :pinchpi_array.put(acc, to_php_key(k), to_php(val))
    end)
  end

  defp to_php(v) when is_list(v) do
    if proplist?(v) do
      Enum.reduce(v, :pinchpi_array.new(), fn {k, val}, acc ->
        :pinchpi_array.put(acc, to_php_key(k), to_php(val))
      end)
    else
      Enum.reduce(v, :pinchpi_array.new(), fn val, acc ->
        :pinchpi_array.append(acc, to_php(val))
      end)
    end
  end

  defp proplist?([]), do: false

  defp proplist?(list) do
    Enum.all?(list, fn
      {k, _val} when is_atom(k) or is_binary(k) or is_integer(k) -> true
      _ -> false
    end)
  end

  defp to_php_key(k) when is_atom(k), do: Atom.to_string(k)
  defp to_php_key(k) when is_binary(k) or is_integer(k), do: k
  defp to_php_key(k), do: inspect(k)

  @asset_extensions ~w(.css .js .map .png .jpg .jpeg .gif .svg .webp .ico .woff .woff2 .ttf .eot .otf)

  defp copy_theme_assets(theme_dir, config) do
    workdir = Application.get_env(:lambdapad, :workdir)
    rel_out = config_output_dir(config)
    output_dir = if is_binary(workdir), do: Path.join(workdir, rel_out || "site"), else: nil

    if is_binary(output_dir) and File.dir?(output_dir) do
      theme_dir
      |> Path.join("**/*")
      |> Path.wildcard()
      |> Enum.each(&copy_theme_asset_file(&1, theme_dir, output_dir))
    end
  end

  defp copy_theme_asset_file(src, theme_dir, output_dir) do
    rel = Path.relative_to(src, theme_dir)
    hidden? = rel |> Path.split() |> Enum.any?(&String.starts_with?(&1, "."))
    ext = src |> Path.extname() |> String.downcase()

    if File.regular?(src) and not hidden? and ext in @asset_extensions do
      dst = Path.join(output_dir, rel)
      File.mkdir_p!(Path.dirname(dst))
      File.cp!(src, dst)
    end
  end

  defp config_output_dir(config) when is_map(config) do
    case Map.get(config, "blog") do
      blog when is_map(blog) -> Map.get(blog, "output_dir", "site")
      blog when is_list(blog) -> :proplists.get_value("output_dir", blog, "site")
      _ -> "site"
    end
  end

  defp config_output_dir(config) when is_list(config) do
    case :proplists.get_value("blog", config, :undefined) do
      blog when is_map(blog) -> Map.get(blog, "output_dir", "site")
      blog when is_list(blog) -> :proplists.get_value("output_dir", blog, "site")
      _ -> "site"
    end
  end

  defp config_output_dir(_), do: "site"
end
