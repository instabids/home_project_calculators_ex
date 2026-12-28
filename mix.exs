defmodule HomeProjectCalculators.MixProject do
  use Mix.Project

  @version "1.0.0"
  @source_url "https://github.com/instabids/home_project_calculators_ex"

  def project do
    [
      app: :home_project_calculators,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description:
        "Zero-dependency Elixir library of 36 pure-math residential sizing calculators and OHQS v1.9.0 offline validators (13-language parity; physical quantities only).",
      package: package(),
      source_url: @source_url,
      homepage_url: "https://instabids.ai/us/calculators"
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    []
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{
        "GitHub" => @source_url,
        "Calculators" => "https://instabids.ai/us/calculators",
        "OHQS" => "https://github.com/instabids/open-home-quote-standard"
      },
      files: ~w(lib mix.exs README.md LICENSE CITATION.cff context7.json .formatter.exs)
    ]
  end
end
