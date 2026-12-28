defmodule HomeProjectCalculatorsTest do
  use ExUnit.Case, async: true

  alias HomeProjectCalculators, as: Calc

  test "package metadata and 36-calculator catalog" do
    assert Calc.version() == "1.0.0"
    assert Calc.ohqs_version() == "1.9.0"

    catalog = Calc.list_calculators()
    assert length(catalog) == 36
    assert catalog |> Enum.map(& &1.slug) |> Enum.uniq() |> length() == 36

    Enum.each(catalog, fn item ->
      assert String.starts_with?(item.web_url, "https://instabids.ai/us/calculators")
      assert function_exported?(Calc, item.function, 1) or
               function_exported?(Calc, item.function, 2) or
               function_exported?(Calc, item.function, 3) or
               function_exported?(Calc, item.function, 4)
    end)
  end

  test "all 36 pure-math calculators match 13-language parity values" do
    rp = Calc.roof_pitch(6.0, 12.0)
    assert rp.rise_per_12 == 6.0
    assert rp.angle_degrees == 26.57
    assert rp.slope_percent == 50.0
    assert rp.pitch_multiplier == 1.118

    rs = Calc.roof_squares(2000.0, 6.0, 10.0, 3, 400.0)
    assert rs.roofing_squares == 24.6
    assert rs.shingle_bundles == 74
    assert rs.underlayment_rolls == 7

    sm = Calc.siding_materials(1200.0, 150.0, 10.0, 10.0)
    assert sm.net_sqft == 1050.0
    assert sm.siding_squares == 11.55
    assert sm.panels_needed == 116

    gd = Calc.gutter_downspout_sizing(1500.0, 4.0, 600.0)
    assert gd.peak_runoff_gpm == 62.34
    assert gd.recommended_downspouts == 3

    cs = Calc.concrete_slab(20.0, 10.0, 4.0, 10.0)
    assert cs.area_sqft == 200.0
    assert cs.total_cubic_yards == 2.716
    assert cs.bags_80lb == 123

    sc = Calc.sonotube_concrete(12.0, 36.0, 4, 10.0)
    assert sc.tube_count == 4
    assert sc.bags_80lb == 18

    at = Calc.asphalt_tonnage(40.0, 12.0, 3.0, 145.0, 5.0)
    assert at.area_sqft == 480.0
    assert at.estimated_tons == 9.14

    db = Calc.deck_boards(16.0, 12.0, 5.5, 0.125, 12.0, 10.0)
    assert db.board_rows == 26
    assert db.boards_needed == 39

    rb = Calc.railing_balusters(10.0, 1.5, 4.0)
    assert rb.balusters_needed == 22
    assert rb.actual_clear_spacing_in <= 4.0

    fm = Calc.fence_materials(100.0, 8.0, 3, 5.5, 0.25, 2, 10.0)
    assert fm.sections == 13
    assert fm.posts_needed == 14
    assert fm.rails_needed == 39
    assert fm.concrete_bags_needed == 28

    bf = Calc.board_feet(2.0, 6.0, 10.0, 8)
    assert bf.board_feet_per_piece == 10.0
    assert bf.total_board_feet == 80.0

    sg = Calc.stair_geometry(108.0, 7.25, 10.5)
    assert sg.riser_count == 15
    assert sg.tread_count == 14
    assert sg.total_run_in == 147.0

    wr = Calc.wheelchair_ramp_slope(24.0, 12.0, 30.0)
    assert wr.run_feet == 24.0
    assert wr.intermediate_landings == 0

    pc = Calc.paint_coverage(800.0, 2, 350.0, 100.0)
    assert pc.net_area_sqft == 700.0
    assert pc.gallons_to_buy == 4

    ds = Calc.drywall_sheets(640.0, 8.0, 4.0, 10.0)
    assert ds.sheets_needed == 22
    assert ds.screws_estimated == 704

    tm = Calc.tile_and_mortar(200.0, 12.0, 12.0, 10.0, 80.0, 100.0)
    assert tm.tiles_needed == 220
    assert tm.thinset_50lb_bags == 3
    assert tm.grout_10lb_bags == 3

    bt = Calc.backsplash_tile(120.0, 18.0, 6.0, 3.0, 15.0)
    assert bt.net_area_sqft == 15.0
    assert bt.tiles_needed == 138

    hf = Calc.hardwood_flooring(20.0, 15.0, 20.0, 10.0)
    assert hf.net_area_sqft == 300.0
    assert hf.boxes_needed == 17

    ca = Calc.carpet_area(15.0, 12.0, 12.0, 10.0)
    assert ca.total_sqft == 198.0
    assert ca.total_sqyd == 22.0
    assert ca.linear_feet_of_roll == 16.5

    ai = Calc.attic_insulation(1200.0, 49.0, 14.0, 3.5, 40.0)
    assert ai.added_r_value == 35.0
    assert ai.added_depth_in == 10.0
    assert ai.bags_needed == 30

    hv = Calc.btu_hvac_sizing(2000.0, 8.0, 25.0)
    assert hv.estimated_btu_per_hr == 50_000
    assert hv.nominal_half_ton_step == 4.5

    cfm = Calc.cfm_airflow(20.0, 15.0, 8.0, 6.0)
    assert cfm.room_volume_cuft == 2400.0
    assert cfm.required_cfm == 240.0

    fan = Calc.bathroom_exhaust_fan(80.0, 9.0)
    assert fan.recommended_min_cfm == 96

    deh = Calc.dehumidifier_sizing(1000.0, "moderate")
    assert deh.recommended_pints_per_day == 35

    wh = Calc.water_heater_sizing(4, 2, 1, 2.0, 1.0)
    assert wh.peak_demand_gpm == 5.0
    assert wh.recommended_tank_fhr_gallons == 88

    ep = Calc.electrical_panel_load(2000.0, 2, 1, 10_000.0, 240.0)
    assert ep.general_connected_va == 10_500
    assert ep.general_demand_va == 5625
    assert ep.total_demand_va == 15_625

    sb = Calc.solar_battery_sizing(30.0, 1.0, 0.85, 0.90)
    assert sb.usable_kwh_required == 30.0
    assert sb.nominal_battery_kwh == 39.22

    mv = Calc.mulch_volume(400.0, 3.0, 2.0)
    assert mv.cubic_feet == 100.0
    assert mv.bags_needed == 50

    gv = Calc.gravel_volume(20.0, 10.0, 4.0, 1.4, 10.0)
    assert gv.cubic_yards == 2.716
    assert gv.estimated_tons == 3.8

    atf = Calc.artificial_turf_area(30.0, 15.0, 15.0, 1.5, 10.0)
    assert atf.net_area_sqft == 450.0
    assert atf.roll_linear_feet == 33.0
    assert atf.infill_pounds == 675.0

    gs = Calc.grass_seed(5000.0, 5.0)
    assert gs.seed_pounds == 25.0

    pp = Calc.pool_pump_sizing(15_000.0, 8.0)
    assert pp.required_gpm == 31.25

    sf = Calc.square_footage(40.0, 25.0)
    assert sf.square_feet == 1000.0
    assert sf.square_yards == 111.111

    cy = Calc.cubic_yards(9.0, 6.0, 3.0)
    assert cy.cubic_feet == 162.0
    assert cy.cubic_yards == 6.0

    pv = Calc.pipe_volume(4.0, 100.0)
    assert pv.us_gallons > 65.0 and pv.liters > 245.0

    tv = Calc.tank_volume_cylinder(6.0, 8.0)
    assert tv.us_gallons > 1690.0 and tv.liters > 6400.0
  end

  test "invalid inputs raise ArgumentError" do
    assert_raise ArgumentError, fn -> Calc.concrete_slab(-1.0, 10.0, 4.0, 10.0) end
    assert_raise ArgumentError, fn -> Calc.siding_materials(100.0, 100.0, 10.0, 10.0) end
    assert_raise ArgumentError, fn -> Calc.dehumidifier_sizing(500.0, "flooded") end
    assert_raise ArgumentError, fn -> Calc.solar_battery_sizing(20.0, 1.0, 1.2, 0.9) end
    assert_raise ArgumentError, fn -> Calc.water_heater_sizing(0, 2, 1, 2.0, 1.0) end
  end
end
