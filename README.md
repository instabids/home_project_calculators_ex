# InstaBids Home Project Calculators (Elixir)

[![Elixir CI](https://github.com/instabids/home_project_calculators_ex/actions/workflows/ci.yml/badge.svg)](https://github.com/instabids/home_project_calculators_ex/actions/workflows/ci.yml)

Zero-dependency **Elixir library** (`HomeProjectCalculators` & `HomeProjectCalculators.OHQS`, compiled with `mix compile --warnings-as-errors`) implementing all **36 pure-math residential trade geometry, sizing, and material-quantity calculators** plus **OHQS `v1.9.0` offline bilingual form, 5-module pack, and municipal city-overlay validators**.

Maintained openly by **InstaBids Labs, Inc.** ([instabids.ai](https://instabids.ai)) under the [MIT License](LICENSE). Strictly physical quantities, engineering sizing, and structured OHQS scope validation only — **zero invented dollar prices**, zero runtime dependencies, zero network calls, zero telemetry.

## 13-Language Pure-Math Parity

Identical rounding and formula outputs across **TypeScript**, **Python**, **Go**, **Swift**, **Rust**, **PHP**, **C# / .NET 8**, **Java 21**, **Ruby**, **Dart 3 / Flutter**, **Kotlin**, **C++20**, and **Elixir**.

## Installation (`mix.exs`)

```elixir
def deps do
  [
    {:home_project_calculators,
     git: "https://github.com/instabids/home_project_calculators_ex.git",
     tag: "v1.0.0"}
  ]
end
```

## Quick Example

```elixir
alias HomeProjectCalculators, as: Calc
alias HomeProjectCalculators.OHQS

slab = Calc.concrete_slab(20.0, 10.0, 4.0, 10.0)
# => %{area_sqft: 200.0, base_cubic_feet: 66.67, total_cubic_feet: 73.33,
#      total_cubic_yards: 2.716, bags_60lb: 163, bags_80lb: 123}

roof = Calc.roof_squares(2000.0, 6.0, 10.0)
# => %{pitch_multiplier: 1.118, sloped_sqft: 2236.07, total_sqft_with_waste: 2459.67,
#      roofing_squares: 24.6, shingle_bundles: 74, underlayment_rolls: 7}

check =
  OHQS.validate_city_overlay(%{
    schema_version: "1.0.0",
    overlay_id: "fl-lighthouse-point__roof-replacement",
    city: "Lighthouse Point",
    state: "FL",
    trade_slug: "roof.replacement",
    status: "published",
    license: "CC-BY-4.0",
    retrieved_on: "2026-12-28",
    disclaimer: "Informational public-record summary only; not legal advice.",
    source_urls: ["https://www.lighthousepointfl.gov/173/Building-Department"],
    verbatim_quotes: [
      %{
        source_url: "https://www.lighthousepointfl.gov/173/Building-Department",
        excerpt: "Roofing permits require dry-in inspection."
      }
    ]
  })
# => %{valid: true, issues: []}
```

## Included Calculators (36)

- **Roofing & Exterior:** `roof_pitch/2`, `roof_squares/5`, `siding_materials/4`, `gutter_downspout_sizing/3`
- **Concrete & Masonry:** `concrete_slab/4`, `sonotube_concrete/4`, `asphalt_tonnage/5`
- **Decking, Fencing & Carpentry:** `deck_boards/6`, `railing_balusters/3`, `fence_materials/7`, `board_feet/4`, `stair_geometry/3`, `wheelchair_ramp_slope/3`
- **Interior Finishes:** `paint_coverage/4`, `drywall_sheets/4`, `tile_and_mortar/6`, `backsplash_tile/5`, `hardwood_flooring/4`, `carpet_area/4`, `attic_insulation/5`
- **HVAC, Plumbing & Electrical:** `btu_hvac_sizing/3`, `cfm_airflow/4`, `bathroom_exhaust_fan/2`, `dehumidifier_sizing/2`, `water_heater_sizing/5`, `electrical_panel_load/5`, `solar_battery_sizing/4`
- **Landscaping & Pool:** `mulch_volume/3`, `gravel_volume/5`, `artificial_turf_area/5`, `grass_seed/2`, `pool_pump_sizing/2`
- **Geometry & Volume:** `square_footage/2`, `cubic_yards/3`, `pipe_volume/2`, `tank_volume_cylinder/2`

## Included OHQS `v1.9.0` Offline Validators (`HomeProjectCalculators.OHQS`)

- `visible_questions/2` — Evaluates RFC 0001 conditional `when` branching (`equals`, `in`, `not_in`).
- `validate_form/1` — Enforces schema version `1.0.0`, `CC-BY-4.0`, `YYYY-MM-DD`, bilingual `en`/`es` prompts, ascending question order, RFC 0001 earlier-question `when` rules, and zero dollar-price figures.
- `validate_five_module_pack/1` — Enforces all 5 OHQS scope modules (`scope_items`, `site_measurements`, `exclusions`, `permit_triggers`, `homeowner_decisions`), bilingual labels, and zero dollar-price figures.
- `validate_city_overlay/1` — Enforces published status, `CC-BY-4.0`, official HTTPS municipal/government URLs, verbatim excerpts, `not legal advice` disclaimer, and zero dollar-price figures.

## Test

```bash
mix compile --warnings-as-errors
mix test
```

## Canonical Links

- **Live Calculator Directory (229+ calculators):** [instabids.ai/us/calculators](https://instabids.ai/us/calculators)
- **Open Home Quote Standard (OHQS `v1.9.0`):** [github.com/instabids/open-home-quote-standard](https://github.com/instabids/open-home-quote-standard)
- **InstaBids Open Source Hub:** [instabids.github.io](https://instabids.github.io/)

> InstaBids is an AI-run marketplace for homeowners and property managers: describe a home job once, by chat or through your own AI assistant, add photos, and contractors bid in writing on the same scope, compared apples to apples, with no phone calls or home visits before you pick. Homeowners anywhere in the US can post a job; once you send it, InstaBids finds contractors to bid on it.

## License & Citation

[MIT License](LICENSE) — © 2026 InstaBids Labs, Inc. See [`CITATION.cff`](CITATION.cff) for BibTeX/APA citation metadata.
