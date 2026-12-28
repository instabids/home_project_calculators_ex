defmodule HomeProjectCalculators do
  @moduledoc """
  Zero-dependency pure-math residential trade geometry, sizing, and material-quantity calculators
  with 13-language numeric parity.

  Maintained openly by InstaBids Labs, Inc. (MIT License).
  Strictly computes physical dimensions, engineering sizing, and material quantities — zero pricing.
  """

  @version "1.0.0"
  @ohqs_version "1.9.0"

  @gal_per_cuft 7.480519
  @liters_per_gal 3.785412
  @sqft_per_acre 43_560.0
  @sqft_per_sqm 10.76391
  @cuft_per_cuyd 27.0
  @cuft_per_cum 35.314667

  @catalog [
    %{slug: "artificial-turf", function: :artificial_turf_area, web_url: "https://instabids.ai/us/calculators/artificial-turf"},
    %{slug: "asphalt", function: :asphalt_tonnage, web_url: "https://instabids.ai/us/calculators/asphalt"},
    %{slug: "attic-insulation-sizing", function: :attic_insulation, web_url: "https://instabids.ai/us/calculators/attic-insulation-sizing"},
    %{slug: "backsplash-tile", function: :backsplash_tile, web_url: "https://instabids.ai/us/calculators/backsplash-tile"},
    %{slug: "bathroom-exhaust-fan", function: :bathroom_exhaust_fan, web_url: "https://instabids.ai/us/calculators/bathroom-exhaust-fan"},
    %{slug: "board-foot", function: :board_feet, web_url: "https://instabids.ai/us/calculators/board-foot"},
    %{slug: "btu-hvac-sizing", function: :btu_hvac_sizing, web_url: "https://instabids.ai/us/calculators/btu-hvac-sizing"},
    %{slug: "carpet", function: :carpet_area, web_url: "https://instabids.ai/us/calculators/carpet"},
    %{slug: "cfm-airflow", function: :cfm_airflow, web_url: "https://instabids.ai/us/calculators/cfm-airflow"},
    %{slug: "concrete", function: :concrete_slab, web_url: "https://instabids.ai/us/calculators/concrete"},
    %{slug: "cubic-yard", function: :cubic_yards, web_url: "https://instabids.ai/us/calculators/cubic-yard"},
    %{slug: "deck-boards", function: :deck_boards, web_url: "https://instabids.ai/us/calculators/deck-boards"},
    %{slug: "dehumidifier-sizing", function: :dehumidifier_sizing, web_url: "https://instabids.ai/us/calculators/dehumidifier-sizing"},
    %{slug: "drywall", function: :drywall_sheets, web_url: "https://instabids.ai/us/calculators/drywall"},
    %{slug: "electrical-panel-load", function: :electrical_panel_load, web_url: "https://instabids.ai/us/calculators/electrical-panel-load"},
    %{slug: "fence-materials", function: :fence_materials, web_url: "https://instabids.ai/us/calculators/fence-materials"},
    %{slug: "grass-seed", function: :grass_seed, web_url: "https://instabids.ai/us/calculators/grass-seed"},
    %{slug: "gravel", function: :gravel_volume, web_url: "https://instabids.ai/us/calculators/gravel"},
    %{slug: "gutter-downspout-sizing", function: :gutter_downspout_sizing, web_url: "https://instabids.ai/us/calculators/gutter-guards"},
    %{slug: "hardwood-flooring", function: :hardwood_flooring, web_url: "https://instabids.ai/us/calculators/hardwood-flooring"},
    %{slug: "mulch", function: :mulch_volume, web_url: "https://instabids.ai/us/calculators/mulch"},
    %{slug: "paint", function: :paint_coverage, web_url: "https://instabids.ai/us/calculators/paint"},
    %{slug: "pipe-volume", function: :pipe_volume, web_url: "https://instabids.ai/us/calculators/pipe-volume"},
    %{slug: "pool-pump-sizing", function: :pool_pump_sizing, web_url: "https://instabids.ai/us/calculators/pool-pump-sizing"},
    %{slug: "railing-baluster", function: :railing_balusters, web_url: "https://instabids.ai/us/calculators/railing-baluster"},
    %{slug: "roof-pitch", function: :roof_pitch, web_url: "https://instabids.ai/us/calculators/roof-pitch"},
    %{slug: "roof-squares", function: :roof_squares, web_url: "https://instabids.ai/us/calculators/roof-squares"},
    %{slug: "siding-materials", function: :siding_materials, web_url: "https://instabids.ai/us/calculators/siding-materials"},
    %{slug: "solar-battery-sizing", function: :solar_battery_sizing, web_url: "https://instabids.ai/us/calculators/solar-battery-sizing"},
    %{slug: "sonotube-concrete", function: :sonotube_concrete, web_url: "https://instabids.ai/us/calculators/sonotube-concrete"},
    %{slug: "square-footage", function: :square_footage, web_url: "https://instabids.ai/us/calculators/square-footage"},
    %{slug: "stair-geometry", function: :stair_geometry, web_url: "https://instabids.ai/us/calculators"},
    %{slug: "tank-volume", function: :tank_volume_cylinder, web_url: "https://instabids.ai/us/calculators/tank-volume"},
    %{slug: "tile-grout-mortar", function: :tile_and_mortar, web_url: "https://instabids.ai/us/calculators/tile-grout-mortar"},
    %{slug: "water-heater-sizing", function: :water_heater_sizing, web_url: "https://instabids.ai/us/calculators/water-heater-sizing"},
    %{slug: "wheelchair-ramp-slope", function: :wheelchair_ramp_slope, web_url: "https://instabids.ai/us/calculators/wheelchair-ramp-slope"}
  ]

  @doc "Returns the library semantic version."
  @spec version() :: String.t()
  def version, do: @version

  @doc "Returns the aligned Open Home Quote Standard (OHQS) version."
  @spec ohqs_version() :: String.t()
  def ohqs_version, do: @ohqs_version

  @doc "Returns sorted metadata for all 36 pure-math residential calculators."
  @spec list_calculators() :: [map()]
  def list_calculators, do: @catalog

  # --- Helpers ---

  defp pos(val, _name) when is_number(val) and val > 0, do: val * 1.0
  defp pos(_val, name), do: raise(ArgumentError, "#{name} must be > 0")

  defp nonneg(val, _name) when is_number(val) and val >= 0, do: val * 1.0
  defp nonneg(_val, name), do: raise(ArgumentError, "#{name} must be >= 0")

  defp pos_int(val, _name) when is_integer(val) and val > 0, do: val
  defp pos_int(_val, name), do: raise(ArgumentError, "#{name} must be a positive integer")

  defp nonneg_int(val, _name) when is_integer(val) and val >= 0, do: val
  defp nonneg_int(_val, name), do: raise(ArgumentError, "#{name} must be a non-negative integer")

  defp r(val, digits \\ 2) do
    factor = :math.pow(10.0, digits)
    Float.round(round(val * factor + 1.0e-12) / factor, digits)
  end
  defp ceil_int(val), do: trunc(:math.ceil(Float.round(val * 1.0, 9)))
  defp hypot(a, b), do: :math.sqrt(a * a + b * b)

  # --- Roofing & Exterior ---

  @doc "Computes roof pitch ratio, angle in degrees, slope percentage, and pitch multiplier."
  @spec roof_pitch(number(), number()) :: map()
  def roof_pitch(rise_in, run_in \\ 12.0) do
    rise = nonneg(rise_in, "rise_in")
    run = pos(run_in, "run_in")
    ratio_12 = rise / run * 12.0
    angle_deg = :math.atan2(rise, run) * 180.0 / :math.pi()
    slope_pct = rise / run * 100.0
    mult = hypot(rise, run) / run

    %{
      pitch_ratio: "#{r(ratio_12, 2)}/12",
      rise_per_12: r(ratio_12, 2),
      angle_degrees: r(angle_deg, 2),
      slope_percent: r(slope_pct, 2),
      pitch_multiplier: r(mult, 4)
    }
  end

  @doc "Computes sloped roof area, roofing squares, shingle bundles, and underlayment rolls."
  @spec roof_squares(number(), number(), number(), pos_integer(), number()) :: map()
  def roof_squares(
        footprint_sqft,
        pitch_rise_per_12 \\ 6.0,
        waste_percent \\ 10.0,
        bundles_per_square \\ 3,
        underlayment_sqft_per_roll \\ 400.0
      ) do
    fp = pos(footprint_sqft, "footprint_sqft")
    rise = nonneg(pitch_rise_per_12, "pitch_rise_per_12")
    waste = nonneg(waste_percent, "waste_percent")
    bps = pos_int(bundles_per_square, "bundles_per_square")
    roll_sqft = pos(underlayment_sqft_per_roll, "underlayment_sqft_per_roll")

    mult = hypot(rise, 12.0) / 12.0
    sloped = fp * mult
    total = sloped * (1.0 + waste / 100.0)
    squares = total / 100.0

    %{
      pitch_multiplier: r(mult, 4),
      sloped_sqft: r(sloped),
      total_sqft_with_waste: r(total),
      roofing_squares: r(squares, 2),
      shingle_bundles: ceil_int(squares * bps),
      underlayment_rolls: ceil_int(total / roll_sqft)
    }
  end

  @doc "Computes net siding area, siding squares, and panel count."
  @spec siding_materials(number(), number(), number(), number()) :: map()
  def siding_materials(
        wall_area_sqft,
        openings_sqft \\ 0.0,
        waste_percent \\ 10.0,
        panel_coverage_sqft \\ 10.0
      ) do
    wall = pos(wall_area_sqft, "wall_area_sqft")
    openings = nonneg(openings_sqft, "openings_sqft")
    if openings >= wall, do: raise(ArgumentError, "openings_sqft must be less than wall_area_sqft")
    waste = nonneg(waste_percent, "waste_percent")
    panel_cov = pos(panel_coverage_sqft, "panel_coverage_sqft")

    net = wall - openings
    total = net * (1.0 + waste / 100.0)

    %{
      net_sqft: r(net),
      total_sqft_with_waste: r(total),
      siding_squares: r(total / 100.0, 2),
      panels_needed: ceil_int(total / panel_cov)
    }
  end

  @doc "Computes peak roof runoff flow rate (GPM) and recommended downspout count."
  @spec gutter_downspout_sizing(number(), number(), number()) :: map()
  def gutter_downspout_sizing(
        roof_drainage_sqft,
        rainfall_in_per_hr \\ 4.0,
        downspout_capacity_sqft \\ 600.0
      ) do
    area = pos(roof_drainage_sqft, "roof_drainage_sqft")
    rain = pos(rainfall_in_per_hr, "rainfall_in_per_hr")
    cap = pos(downspout_capacity_sqft, "downspout_capacity_sqft")
    peak_gpm = area * rain * 0.01039

    %{
      roof_drainage_sqft: r(area),
      peak_runoff_gpm: r(peak_gpm, 2),
      recommended_downspouts: max(1, ceil_int(area / cap))
    }
  end

  # --- Concrete, Masonry & Paving ---

  @doc "Computes concrete slab volume (cu ft, cu yd) and 60 lb / 80 lb premix bag counts."
  @spec concrete_slab(number(), number(), number(), number()) :: map()
  def concrete_slab(length_ft, width_ft, thickness_in \\ 4.0, waste_percent \\ 10.0) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    t = pos(thickness_in, "thickness_in")
    waste = nonneg(waste_percent, "waste_percent")

    base_cuft = l * w * (t / 12.0)
    total_cuft = base_cuft * (1.0 + waste / 100.0)

    %{
      area_sqft: r(l * w),
      base_cubic_feet: r(base_cuft),
      total_cubic_feet: r(total_cuft),
      total_cubic_yards: r(total_cuft / @cuft_per_cuyd, 3),
      bags_60lb: ceil_int(total_cuft / 0.45),
      bags_80lb: ceil_int(total_cuft / 0.60)
    }
  end

  @doc "Computes cylindrical concrete footing tube volume and 80 lb bag counts."
  @spec sonotube_concrete(number(), number(), pos_integer(), number()) :: map()
  def sonotube_concrete(diameter_in, depth_in, tube_count \\ 1, waste_percent \\ 10.0) do
    diam_ft = pos(diameter_in, "diameter_in") / 12.0
    depth_ft = pos(depth_in, "depth_in") / 12.0
    count = pos_int(tube_count, "tube_count")
    waste = nonneg(waste_percent, "waste_percent")

    per_tube = :math.pi() * :math.pow(diam_ft / 2.0, 2) * depth_ft
    total = per_tube * count * (1.0 + waste / 100.0)

    %{
      tube_count: count,
      cubic_feet_per_tube: r(per_tube, 3),
      total_cubic_feet: r(total, 3),
      total_cubic_yards: r(total / @cuft_per_cuyd, 3),
      bags_80lb: ceil_int(total / 0.60)
    }
  end

  @doc "Computes hot-mix asphalt volume and compacted short tons."
  @spec asphalt_tonnage(number(), number(), number(), number(), number()) :: map()
  def asphalt_tonnage(
        length_ft,
        width_ft,
        compacted_depth_in \\ 3.0,
        density_lb_per_cuft \\ 145.0,
        waste_percent \\ 5.0
      ) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    d = pos(compacted_depth_in, "compacted_depth_in")
    density = pos(density_lb_per_cuft, "density_lb_per_cuft")
    waste = nonneg(waste_percent, "waste_percent")

    cuft = l * w * (d / 12.0) * (1.0 + waste / 100.0)
    tons = cuft * density / 2000.0

    %{
      area_sqft: r(l * w),
      cubic_yards: r(cuft / @cuft_per_cuyd, 3),
      estimated_tons: r(tons, 2)
    }
  end

  # --- Decking, Fencing & Carpentry ---

  @doc "Computes deck surface board rows, linear feet, and stock board counts."
  @spec deck_boards(number(), number(), number(), number(), number(), number()) :: map()
  def deck_boards(
        deck_length_ft,
        deck_width_ft,
        board_width_in \\ 5.5,
        board_gap_in \\ 0.125,
        board_length_ft \\ 12.0,
        waste_percent \\ 10.0
      ) do
    d_len = pos(deck_length_ft, "deck_length_ft")
    d_wid = pos(deck_width_ft, "deck_width_ft")
    b_wid = pos(board_width_in, "board_width_in")
    gap = nonneg(board_gap_in, "board_gap_in")
    b_len = pos(board_length_ft, "board_length_ft")
    waste = nonneg(waste_percent, "waste_percent")

    rows = ceil_int(d_wid * 12.0 / (b_wid + gap))
    total_lin = rows * d_len * (1.0 + waste / 100.0)

    %{
      deck_area_sqft: r(d_len * d_wid),
      board_rows: rows,
      total_linear_feet: r(total_lin),
      boards_needed: ceil_int(total_lin / b_len)
    }
  end

  @doc "Computes railing baluster count and actual clear/on-center spacing."
  @spec railing_balusters(number(), number(), number()) :: map()
  def railing_balusters(railing_length_ft, baluster_width_in \\ 1.5, max_clear_spacing_in \\ 4.0) do
    run_in = pos(railing_length_ft, "railing_length_ft") * 12.0
    b_wid = pos(baluster_width_in, "baluster_width_in")
    max_gap = pos(max_clear_spacing_in, "max_clear_spacing_in")

    n = max(1, ceil_int((run_in - max_gap) / (b_wid + max_gap)))
    actual_gap = (run_in - n * b_wid) / (n + 1)

    %{
      balusters_needed: n,
      actual_clear_spacing_in: r(actual_gap, 3),
      on_center_spacing_in: r(actual_gap + b_wid, 3)
    }
  end

  @doc "Computes fence sections, posts, horizontal rails, pickets, and footing concrete bags."
  @spec fence_materials(
          number(),
          number(),
          pos_integer(),
          number(),
          number(),
          non_neg_integer(),
          number()
        ) :: map()
  def fence_materials(
        run_length_ft,
        post_spacing_ft \\ 8.0,
        rails_per_section \\ 3,
        picket_width_in \\ 5.5,
        picket_gap_in \\ 0.25,
        concrete_bags_per_post \\ 2,
        waste_percent \\ 10.0
      ) do
    run = pos(run_length_ft, "run_length_ft")
    spacing = pos(post_spacing_ft, "post_spacing_ft")
    rails = pos_int(rails_per_section, "rails_per_section")
    p_wid = pos(picket_width_in, "picket_width_in")
    p_gap = nonneg(picket_gap_in, "picket_gap_in")
    bags_post = nonneg_int(concrete_bags_per_post, "concrete_bags_per_post")
    waste = nonneg(waste_percent, "waste_percent")

    sections = ceil_int(run / spacing)
    posts = sections + 1
    base_pickets = ceil_int(run * 12.0 / (p_wid + p_gap))
    total_pickets = ceil_int(base_pickets * (1.0 + waste / 100.0))

    %{
      sections: sections,
      posts_needed: posts,
      rails_needed: sections * rails,
      pickets_needed: total_pickets,
      concrete_bags_needed: posts * bags_post
    }
  end

  @doc "Computes lumber volume in board feet."
  @spec board_feet(number(), number(), number(), pos_integer()) :: map()
  def board_feet(thickness_in, width_in, length_ft, quantity \\ 1) do
    t = pos(thickness_in, "thickness_in")
    w = pos(width_in, "width_in")
    l = pos(length_ft, "length_ft")
    qty = pos_int(quantity, "quantity")
    per_piece = t * w * l / 12.0

    %{
      board_feet_per_piece: r(per_piece, 3),
      total_board_feet: r(per_piece * qty, 3),
      quantity: qty
    }
  end

  @doc "Computes stair riser count, actual riser height, tread count, total run, and stringer length."
  @spec stair_geometry(number(), number(), number()) :: map()
  def stair_geometry(total_rise_in, target_riser_in \\ 7.25, tread_depth_in \\ 10.5) do
    rise = pos(total_rise_in, "total_rise_in")
    target = pos(target_riser_in, "target_riser_in")
    tread = pos(tread_depth_in, "tread_depth_in")

    risers = max(1, round(rise / target))
    actual_riser = rise / risers
    treads = max(0, risers - 1)
    total_run = treads * tread
    stringer = hypot(rise, total_run)

    %{
      riser_count: risers,
      actual_riser_in: r(actual_riser, 3),
      tread_count: treads,
      tread_depth_in: r(tread, 2),
      total_run_in: r(total_run, 2),
      stringer_length_in: r(stringer, 2)
    }
  end

  @doc "Computes wheelchair ramp horizontal run, incline angle, and intermediate landings."
  @spec wheelchair_ramp_slope(number(), number(), number()) :: map()
  def wheelchair_ramp_slope(
        rise_in,
        slope_ratio_denominator \\ 12.0,
        max_single_run_ft \\ 30.0
      ) do
    rise = pos(rise_in, "rise_in")
    denom = pos(slope_ratio_denominator, "slope_ratio_denominator")
    max_run = pos(max_single_run_ft, "max_single_run_ft")

    run_in = rise * denom
    run_ft = run_in / 12.0
    angle = :math.atan2(1.0, denom) * 180.0 / :math.pi()
    landings = max(0, ceil_int(run_ft / max_run) - 1)

    %{
      slope_ratio: "1:#{r(denom, 1)}",
      run_inches: r(run_in, 2),
      run_feet: r(run_ft, 2),
      angle_degrees: r(angle, 2),
      intermediate_landings: landings
    }
  end

  # --- Interior Finishes, Insulation & Flooring ---

  @doc "Computes net paintable area and required gallons / quarts across multiple coats."
  @spec paint_coverage(number(), pos_integer(), number(), number()) :: map()
  def paint_coverage(
        wall_area_sqft,
        coats \\ 2,
        coverage_sqft_per_gallon \\ 350.0,
        openings_sqft \\ 0.0
      ) do
    wall = pos(wall_area_sqft, "wall_area_sqft")
    openings = nonneg(openings_sqft, "openings_sqft")
    if openings >= wall, do: raise(ArgumentError, "openings_sqft must be less than wall_area_sqft")
    c = pos_int(coats, "coats")
    cov = pos(coverage_sqft_per_gallon, "coverage_sqft_per_gallon")

    net = wall - openings
    total_area = net * c
    exact_gal = total_area / cov

    %{
      net_area_sqft: r(net),
      total_coat_area_sqft: r(total_area),
      exact_gallons: r(exact_gal, 2),
      gallons_to_buy: ceil_int(exact_gal),
      quarts_equivalent: ceil_int(exact_gal * 4.0)
    }
  end

  @doc "Computes drywall sheet count, joint tape linear feet, and fastener count."
  @spec drywall_sheets(number(), number(), number(), number()) :: map()
  def drywall_sheets(
        surface_area_sqft,
        sheet_length_ft \\ 8.0,
        sheet_width_ft \\ 4.0,
        waste_percent \\ 10.0
      ) do
    area = pos(surface_area_sqft, "surface_area_sqft")
    s_len = pos(sheet_length_ft, "sheet_length_ft")
    s_wid = pos(sheet_width_ft, "sheet_width_ft")
    waste = nonneg(waste_percent, "waste_percent")

    sheet_sqft = s_len * s_wid
    total = area * (1.0 + waste / 100.0)
    sheets = ceil_int(total / sheet_sqft)

    %{
      total_area_sqft: r(total),
      sheet_area_sqft: r(sheet_sqft),
      sheets_needed: sheets,
      joint_tape_feet: ceil_int(sheets * (s_len + s_wid)),
      screws_estimated: sheets * 32
    }
  end

  @doc "Computes tile count, 50 lb thinset mortar bags, and 10 lb grout bags."
  @spec tile_and_mortar(number(), number(), number(), number(), number(), number()) :: map()
  def tile_and_mortar(
        area_sqft,
        tile_length_in \\ 12.0,
        tile_width_in \\ 12.0,
        waste_percent \\ 10.0,
        mortar_sqft_per_50lb_bag \\ 80.0,
        grout_sqft_per_10lb_bag \\ 100.0
      ) do
    area = pos(area_sqft, "area_sqft")
    t_len = pos(tile_length_in, "tile_length_in")
    t_wid = pos(tile_width_in, "tile_width_in")
    waste = nonneg(waste_percent, "waste_percent")
    m_cov = pos(mortar_sqft_per_50lb_bag, "mortar_sqft_per_50lb_bag")
    g_cov = pos(grout_sqft_per_10lb_bag, "grout_sqft_per_10lb_bag")

    tile_sqft = t_len * t_wid / 144.0
    total = area * (1.0 + waste / 100.0)

    %{
      total_area_sqft: r(total),
      tiles_needed: ceil_int(total / tile_sqft),
      thinset_50lb_bags: ceil_int(total / m_cov),
      grout_10lb_bags: ceil_int(total / g_cov)
    }
  end

  @doc "Computes kitchen or bath backsplash area and tile count."
  @spec backsplash_tile(number(), number(), number(), number(), number()) :: map()
  def backsplash_tile(
        width_in,
        height_in,
        tile_length_in \\ 6.0,
        tile_width_in \\ 3.0,
        waste_percent \\ 15.0
      ) do
    w = pos(width_in, "width_in")
    h = pos(height_in, "height_in")
    tl = pos(tile_length_in, "tile_length_in")
    tw = pos(tile_width_in, "tile_width_in")
    waste = nonneg(waste_percent, "waste_percent")

    net = w * h / 144.0
    total = net * (1.0 + waste / 100.0)
    tile_sqft = tl * tw / 144.0

    %{
      net_area_sqft: r(net),
      total_area_sqft: r(total),
      tiles_needed: ceil_int(total / tile_sqft)
    }
  end

  @doc "Computes hardwood/laminate flooring area and cartons/boxes required."
  @spec hardwood_flooring(number(), number(), number(), number()) :: map()
  def hardwood_flooring(length_ft, width_ft, sqft_per_box \\ 20.0, waste_percent \\ 10.0) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    box = pos(sqft_per_box, "sqft_per_box")
    waste = nonneg(waste_percent, "waste_percent")

    net = l * w
    total = net * (1.0 + waste / 100.0)

    %{
      net_area_sqft: r(net),
      total_area_sqft: r(total),
      boxes_needed: ceil_int(total / box)
    }
  end

  @doc "Computes carpet square feet, square yards, and roll linear feet."
  @spec carpet_area(number(), number(), number(), number()) :: map()
  def carpet_area(length_ft, width_ft, roll_width_ft \\ 12.0, waste_percent \\ 10.0) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    roll_w = pos(roll_width_ft, "roll_width_ft")
    waste = nonneg(waste_percent, "waste_percent")

    total = l * w * (1.0 + waste / 100.0)

    %{
      total_sqft: r(total),
      total_sqyd: r(total / 9.0, 2),
      linear_feet_of_roll: r(total / roll_w, 2)
    }
  end

  @doc "Computes added attic R-value, blown-in depth in inches, and bag count."
  @spec attic_insulation(number(), number(), number(), number(), number()) :: map()
  def attic_insulation(
        attic_area_sqft,
        target_r_value \\ 49.0,
        existing_r_value \\ 0.0,
        r_per_inch \\ 3.5,
        bag_coverage_sqft_at_r_added \\ 40.0
      ) do
    area = pos(attic_area_sqft, "attic_area_sqft")
    target = pos(target_r_value, "target_r_value")
    existing = nonneg(existing_r_value, "existing_r_value")
    rpi = pos(r_per_inch, "r_per_inch")
    bag_cov = pos(bag_coverage_sqft_at_r_added, "bag_coverage_sqft_at_r_added")

    added_r = max(0.0, target - existing)
    added_in = added_r / rpi
    bags = if added_r == 0.0, do: 0, else: ceil_int(area / bag_cov)

    %{
      added_r_value: r(added_r, 1),
      added_depth_in: r(added_in, 2),
      bags_needed: bags
    }
  end

  # --- HVAC, Ventilation, Plumbing & Electrical Sizing ---

  @doc "Computes baseline HVAC BTU/hr, tons, and nominal half-ton step."
  @spec btu_hvac_sizing(number(), number(), number()) :: map()
  def btu_hvac_sizing(conditioned_sqft, ceiling_height_ft \\ 8.0, btu_per_sqft \\ 25.0) do
    area = pos(conditioned_sqft, "conditioned_sqft")
    height = pos(ceiling_height_ft, "ceiling_height_ft")
    factor = pos(btu_per_sqft, "btu_per_sqft")

    btu = area * factor * (height / 8.0)
    tons = btu / 12_000.0

    %{
      estimated_btu_per_hr: round(btu),
      estimated_tons: r(tons, 2),
      nominal_half_ton_step: r(ceil_int(tons * 2.0) / 2.0, 1)
    }
  end

  @doc "Computes room volume (cu ft) and required ventilation airflow (CFM)."
  @spec cfm_airflow(number(), number(), number(), number()) :: map()
  def cfm_airflow(length_ft, width_ft, height_ft \\ 8.0, air_changes_per_hour \\ 6.0) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    h = pos(height_ft, "height_ft")
    ach = pos(air_changes_per_hour, "air_changes_per_hour")

    vol = l * w * h
    cfm = vol * ach / 60.0

    %{
      room_volume_cuft: r(vol),
      required_cfm: r(cfm, 1)
    }
  end

  @doc "Computes minimum bathroom exhaust fan CFM (1 CFM/sq ft and 8 ACH rules, min 50 CFM)."
  @spec bathroom_exhaust_fan(number(), number()) :: map()
  def bathroom_exhaust_fan(area_sqft, ceiling_height_ft \\ 8.0) do
    area = pos(area_sqft, "area_sqft")
    height = pos(ceiling_height_ft, "ceiling_height_ft")
    by_area = area
    by_ach = area * height * 8.0 / 60.0
    rec = Enum.max([50.0, by_area, by_ach])

    %{
      cfm_by_area: r(by_area, 1),
      cfm_by_8_ach: r(by_ach, 1),
      recommended_min_cfm: ceil_int(rec)
    }
  end

  @doc "Computes residential dehumidifier capacity in pints/day."
  @spec dehumidifier_sizing(number(), String.t()) :: map()
  def dehumidifier_sizing(area_sqft, dampness \\ "moderate") when is_binary(dampness) do
    area = pos(area_sqft, "area_sqft")
    key = dampness |> String.trim() |> String.downcase()

    factor =
      case key do
        "mild" -> 0.025
        "moderate" -> 0.035
        "very_damp" -> 0.050
        "wet" -> 0.065
        _ -> raise(ArgumentError, "dampness must be one of mild, moderate, very_damp, wet")
      end

    pints = max(20.0, area * factor)

    %{
      area_sqft: r(area),
      dampness: key,
      recommended_pints_per_day: ceil_int(pints)
    }
  end

  @doc "Computes storage-tank First-Hour Rating (FHR) gallons and tankless peak flow rate (GPM)."
  @spec water_heater_sizing(
          pos_integer(),
          non_neg_integer(),
          non_neg_integer(),
          number(),
          number()
        ) :: map()
  def water_heater_sizing(
        occupants,
        simultaneous_showers \\ 2,
        simultaneous_faucets \\ 1,
        shower_gpm \\ 2.0,
        faucet_gpm \\ 1.0
      ) do
    occ = pos_int(occupants, "occupants")
    showers = nonneg_int(simultaneous_showers, "simultaneous_showers")
    faucets = nonneg_int(simultaneous_faucets, "simultaneous_faucets")
    s_gpm = pos(shower_gpm, "shower_gpm")
    f_gpm = pos(faucet_gpm, "faucet_gpm")

    peak_gpm = showers * s_gpm + faucets * f_gpm
    fhr = max(40, 20 + occ * 12 + showers * 10)

    %{
      occupants: occ,
      peak_demand_gpm: r(peak_gpm, 2),
      recommended_tank_fhr_gallons: fhr
    }
  end

  @doc "Computes simplified residential lighting + appliance demand VA and estimated amps."
  @spec electrical_panel_load(
          number(),
          non_neg_integer(),
          non_neg_integer(),
          number(),
          number()
        ) :: map()
  def electrical_panel_load(
        conditioned_sqft,
        small_appliance_circuits \\ 2,
        laundry_circuits \\ 1,
        fixed_appliances_va \\ 0.0,
        voltage \\ 240.0
      ) do
    area = pos(conditioned_sqft, "conditioned_sqft")
    sa = nonneg_int(small_appliance_circuits, "small_appliance_circuits")
    laundry = nonneg_int(laundry_circuits, "laundry_circuits")
    fixed = nonneg(fixed_appliances_va, "fixed_appliances_va")
    volts = pos(voltage, "voltage")

    general_va = area * 3.0 + sa * 1500.0 + laundry * 1500.0
    demand_general = min(3000.0, general_va) + max(0.0, general_va - 3000.0) * 0.35
    total_demand = demand_general + fixed
    amps = total_demand / volts

    %{
      general_connected_va: round(general_va),
      general_demand_va: round(demand_general),
      total_demand_va: round(total_demand),
      estimated_amps: r(amps, 1)
    }
  end

  @doc "Computes usable and nominal residential battery storage capacity in kWh."
  @spec solar_battery_sizing(number(), number(), number(), number()) :: map()
  def solar_battery_sizing(
        daily_load_kwh,
        backup_days \\ 1.0,
        depth_of_discharge \\ 0.85,
        round_trip_efficiency \\ 0.90
      ) do
    load = pos(daily_load_kwh, "daily_load_kwh")
    days = pos(backup_days, "backup_days")
    dod = pos(depth_of_discharge, "depth_of_discharge")
    eff = pos(round_trip_efficiency, "round_trip_efficiency")

    if dod > 1.0 or eff > 1.0 do
      raise(ArgumentError, "depth_of_discharge and round_trip_efficiency must be <= 1.0")
    end

    usable = load * days
    nominal = usable / (dod * eff)

    %{
      usable_kwh_required: r(usable, 2),
      nominal_battery_kwh: r(nominal, 2)
    }
  end

  # --- Landscaping, Grading & Pool ---

  @doc "Computes bulk mulch volume (cu ft, cu yd) and standard bag counts."
  @spec mulch_volume(number(), number(), number()) :: map()
  def mulch_volume(area_sqft, depth_in \\ 3.0, bag_cuft \\ 2.0) do
    area = pos(area_sqft, "area_sqft")
    depth = pos(depth_in, "depth_in")
    bag = pos(bag_cuft, "bag_cuft")
    cuft = area * (depth / 12.0)

    %{
      cubic_feet: r(cuft, 2),
      cubic_yards: r(cuft / @cuft_per_cuyd, 3),
      bags_needed: ceil_int(cuft / bag)
    }
  end

  @doc "Computes crushed stone/gravel volume (cubic yards) and estimated weight in short tons."
  @spec gravel_volume(number(), number(), number(), number(), number()) :: map()
  def gravel_volume(
        length_ft,
        width_ft,
        depth_in \\ 4.0,
        tons_per_cubic_yard \\ 1.4,
        waste_percent \\ 10.0
      ) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    d = pos(depth_in, "depth_in")
    tpy = pos(tons_per_cubic_yard, "tons_per_cubic_yard")
    waste = nonneg(waste_percent, "waste_percent")

    cuyd = l * w * (d / 12.0) / @cuft_per_cuyd * (1.0 + waste / 100.0)

    %{
      area_sqft: r(l * w),
      cubic_yards: r(cuyd, 3),
      estimated_tons: r(cuyd * tpy, 2)
    }
  end

  @doc "Computes artificial turf area, roll linear feet, and infill pounds."
  @spec artificial_turf_area(number(), number(), number(), number(), number()) :: map()
  def artificial_turf_area(
        length_ft,
        width_ft,
        roll_width_ft \\ 15.0,
        infill_lbs_per_sqft \\ 1.5,
        waste_percent \\ 10.0
      ) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    rw = pos(roll_width_ft, "roll_width_ft")
    infill = nonneg(infill_lbs_per_sqft, "infill_lbs_per_sqft")
    waste = nonneg(waste_percent, "waste_percent")

    net = l * w
    total = net * (1.0 + waste / 100.0)

    %{
      net_area_sqft: r(net),
      total_area_sqft: r(total),
      roll_linear_feet: r(total / rw, 2),
      infill_pounds: r(net * infill, 1)
    }
  end

  @doc "Computes lawn grass seed weight in pounds."
  @spec grass_seed(number(), number()) :: map()
  def grass_seed(area_sqft, lbs_per_1000_sqft \\ 5.0) do
    area = pos(area_sqft, "area_sqft")
    rate = pos(lbs_per_1000_sqft, "lbs_per_1000_sqft")

    %{
      area_sqft: r(area),
      seed_pounds: r(area / 1000.0 * rate, 2)
    }
  end

  @doc "Computes required pool circulation pump flow rate in GPM."
  @spec pool_pump_sizing(number(), number()) :: map()
  def pool_pump_sizing(pool_gallons, turnover_hours \\ 8.0) do
    gal = pos(pool_gallons, "pool_gallons")
    hrs = pos(turnover_hours, "turnover_hours")

    %{
      pool_gallons: r(gal, 1),
      turnover_hours: r(hrs, 2),
      required_gpm: r(gal / (hrs * 60.0), 2)
    }
  end

  # --- Universal Geometry & Volume ---

  @doc "Computes area in square feet, square yards, square meters, and acres."
  @spec square_footage(number(), number()) :: map()
  def square_footage(length_ft, width_ft) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    sqft = l * w

    %{
      square_feet: r(sqft, 2),
      square_yards: r(sqft / 9.0, 3),
      square_meters: r(sqft / @sqft_per_sqm, 3),
      acres: r(sqft / @sqft_per_acre, 5)
    }
  end

  @doc "Computes rectangular volume in cubic feet, cubic yards, and cubic meters."
  @spec cubic_yards(number(), number(), number()) :: map()
  def cubic_yards(length_ft, width_ft, depth_ft) do
    l = pos(length_ft, "length_ft")
    w = pos(width_ft, "width_ft")
    d = pos(depth_ft, "depth_ft")
    cuft = l * w * d

    %{
      cubic_feet: r(cuft, 3),
      cubic_yards: r(cuft / @cuft_per_cuyd, 3),
      cubic_meters: r(cuft / @cuft_per_cum, 3)
    }
  end

  @doc "Computes internal cylindrical pipe volume in cubic feet, US gallons, and liters."
  @spec pipe_volume(number(), number()) :: map()
  def pipe_volume(inner_diameter_in, length_ft) do
    d_ft = pos(inner_diameter_in, "inner_diameter_in") / 12.0
    l = pos(length_ft, "length_ft")
    cuft = :math.pi() * :math.pow(d_ft / 2.0, 2) * l
    gal = cuft * @gal_per_cuft

    %{
      cubic_feet: r(cuft, 4),
      us_gallons: r(gal, 3),
      liters: r(gal * @liters_per_gal, 3)
    }
  end

  @doc "Computes vertical cylindrical tank capacity in cubic feet, US gallons, and liters."
  @spec tank_volume_cylinder(number(), number()) :: map()
  def tank_volume_cylinder(diameter_ft, height_ft) do
    d = pos(diameter_ft, "diameter_ft")
    h = pos(height_ft, "height_ft")
    cuft = :math.pi() * :math.pow(d / 2.0, 2) * h
    gal = cuft * @gal_per_cuft

    %{
      cubic_feet: r(cuft, 2),
      us_gallons: r(gal, 2),
      liters: r(gal * @liters_per_gal, 2)
    }
  end
end
