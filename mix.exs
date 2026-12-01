defmodule Lambdapad.MixProject do
  use Mix.Project

  def project do
    [
      name: "Lambdapad",
      description: "Static website generator",
      app: :lambdapad,
      version: "0.13.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      escript: escript(),
      homepage_url: "https://lambdapad.com"
    ]
  end

  def cli do
    [
      preferred_envs: [
        check: :test,
        prisma: :test
      ]
    ]
  end

  defp escript do
    if Mix.env() == :dev and is_nil(System.get_env("IGNORE_BUILD_WARNING")) do
      IO.warn(
        """
        This script generated is including dependencies like ex_check,
        dialyxir, credo, and all of the development tools which aren't
        needed for production, use this command instead for generating
        the correct build:

        MIX_ENV=prod mix escript.build
        """,
        []
      )
    end

    [
      main_module: Lambdapad.Cli,
      name: "lpad"
    ]
  end

  def application do
    [
      extra_applications: [:logger, :eex, :inets, :ssl, :mix],
      included_applications: [:esbuild, :tailwind]
    ]
  end

  defp deps do
    [
      {:padmark, github: "lambdapad/padmark"},
      {:erlydtl, github: "lambdapad/erlydtl"},
      {:pockets, "~> 1.0"},
      {:toml, "~> 0.6"},
      {:optimus, "~> 0.3"},
      {:bandit, "~> 1.12"},
      {:plug, "~> 1.20"},
      {:floki, "~> 0.30"},
      {:phoenix_html, "~> 4.1"},
      {:gettext, "~> 1.0"},
      {:pinchpi, path: "../../Altenwald/pinchpi"},

      # included applications
      {:esbuild, "~> 0.9", runtime: false},
      {:tailwind, "~> 0.3", runtime: false},

      # dependencies only for check, use `MIX_ENV=prod mix escript.build` for
      # generating the production script avoiding including these.
      {:ex_doc, "~> 0.24", runtime: false, only: [:dev, :test]},
      {:ex_check, "~> 0.14", runtime: false, only: [:dev, :test]},
      {:prisma, github: "altenwald/prisma", runtime: false, only: [:dev, :test]},
      {:doctor, "~> 0.19", runtime: false, only: [:dev, :test]},
      {:credo, "~> 1.6", runtime: false, only: [:dev, :test]}
    ]
  end
end
