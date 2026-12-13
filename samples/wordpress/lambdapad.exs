import Lambdapad

theme = System.get_env("WP_THEME", "hemingway")

supported_themes = %{
  "hemingway" => "hemingway/singular.php",
  "twentytwentyone" => "twentytwentyone/page.php",
  "twentyseventeen" => "twentyseventeen/page.php",
  "generatepress" => "generatepress/page.php",
  "astra" => "astra/page.php"
}

template_file =
  Map.get(supported_themes, theme) ||
    raise "Unsupported WP_THEME=#{inspect(theme)}. Available: #{Enum.join(Map.keys(supported_themes), ", ")}"

templates_dir = Path.join(__DIR__, "templates")
theme_dir = Path.join(templates_dir, theme)

if theme != "hemingway" and not File.dir?(theme_dir) do
  url = ~c"https://downloads.wordpress.org/theme/#{theme}.latest-stable.zip"
  IO.puts("Downloading #{theme} theme from wordpress.org...")
  :inets.start()
  :ssl.start()

  http_opts = [
    ssl: [
      verify: :verify_peer,
      cacerts: :public_key.cacerts_get(),
      customize_hostname_check: [
        match_fun: :public_key.pkix_verify_hostname_match_fun(:https)
      ]
    ]
  ]

  case :httpc.request(:get, {url, []}, http_opts, body_format: :binary) do
    {:ok, {{_, 200, _}, _headers, zip_bin}} ->
      {:ok, _files} = :zip.unzip(zip_bin, [{:cwd, String.to_charlist(templates_dir)}])

    other ->
      raise "Failed to download #{theme} from #{url}: #{inspect(other)}"
  end
end

Application.put_env(:lambdapad, :sample_wp_template, template_file)

blog do
  config do
    set from: "config.toml"
  end

  pages "index" do
    set from: "pages/hello.md"
    set(template: Application.get_env(:lambdapad, :sample_wp_template))
    set format: :wordpress
    set uri: "/"
    set var_name: "page"
  end
end
