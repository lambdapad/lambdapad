defmodule Lambdapad.Html.Wordpress do
  @moduledoc """
  WordPress PHP theme rendering backend using PinchPi.
  """

  @behaviour Lambdapad.Html

  @wp_version "6.0"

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

    {:module, mod, _bin, _term} = Module.create(mod_name, ast, Macro.Env.location(__ENV__))
    mod
  end

  def init(name, template, workdir) when is_binary(name) and is_binary(template) do
    filepath = Path.join([workdir, "templates", template])

    %{
      code: File.read!(filepath),
      template: filepath,
      workdir: workdir
    }
  end

  def get_path(filename, php_file) do
    filename
    |> Path.dirname()
    |> Path.join(php_file)
  end

  def render(vars, %{template: filename, code: code}, config) do
    theme_dir = Path.dirname(filename)
    functions = get_path(filename, "functions.php")

    entry_code =
      if File.regular?(functions) do
        "<?php\ninclude #{inspect(functions)};\n?>\n" <> code
      else
        code
      end

    opts = %{
      extensions: [Lambdapad.Html.Wordpress.Theme],
      include_paths: [Path.join(theme_dir, "**")],
      file: filename,
      cwd: theme_dir,
      code_cache: :pinchpi.default_cache(),
      globals: %{
        "_BLOG" => to_php(vars),
        "_CONFIG" => to_php(config),
        "_TEMPLATE" => filename,
        "wp_version" => @wp_version
      }
    }

    case :pinchpi.eval(entry_code, opts) do
      {:ok, html, _ret} ->
        html

      {:error, reason} ->
        raise "WordPress template error in #{filename}: #{inspect(reason)}"
    end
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
end
