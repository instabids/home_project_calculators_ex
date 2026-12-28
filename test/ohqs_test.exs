defmodule HomeProjectCalculators.OHQSTest do
  use ExUnit.Case, async: true

  alias HomeProjectCalculators.OHQS

  @valid_form %{
    schema_version: "1.0.0",
    form_id: "roof.replacement.v1",
    license: "CC-BY-4.0",
    updated_on: "2026-12-28",
    trade: %{
      slug: "roof.replacement",
      category: "exterior",
      label: %{en: "Roof Replacement", es: "Reemplazo de techo"}
    },
    title: %{en: "Roof Replacement Scope Form", es: "Formulario de alcance de techo"},
    questions: [
      %{
        id: "material_type",
        order: 1,
        answer_type: "single_select",
        required: true,
        prompt: %{en: "Select roofing material", es: "Seleccione el material del techo"},
        options: [
          %{value: "asphalt", label: %{en: "Architectural asphalt", es: "Asfalto arquitectonico"}},
          %{value: "metal", label: %{en: "Standing seam metal", es: "Metal de junta alzada"}}
        ],
        when: nil
      },
      %{
        id: "tear_off_layers",
        order: 2,
        answer_type: "number",
        required: true,
        prompt: %{en: "Existing shingle layers", es: "Capas existentes de tejas"},
        options: [],
        when: %{question_id: "material_type", op: "equals", values: ["asphalt"]}
      }
    ]
  }

  test "validate_form and RFC 0001 visible_questions pass on valid form" do
    res = OHQS.validate_form(@valid_form)
    assert res.valid
    assert res.issues == []

    assert length(OHQS.visible_questions(@valid_form, %{"material_type" => "asphalt"})) == 2
    assert length(OHQS.visible_questions(@valid_form, %{"material_type" => "metal"})) == 1
  end

  test "validate_form rejects bad license, forward ref, and dollar figure" do
    bad_q1 = Map.put(hd(@valid_form.questions), :when, %{question_id: "tear_off_layers", op: "equals", values: ["2"]})
    bad_q2 = put_in(Enum.at(@valid_form.questions, 1).prompt.en, "Costs " <> "$" <> "500 extra?")

    bad = %{@valid_form | license: "MIT", questions: [bad_q1, bad_q2]}
    res = OHQS.validate_form(bad)
    refute res.valid
    assert length(res.issues) >= 3
  end

  test "validate_five_module_pack accepts valid pack and rejects missing module / price" do
    pack = %{
      schema_version: "1.0.0",
      trade_slug: "roof.replacement",
      license: "CC-BY-4.0",
      updated_on: "2026-12-28",
      scope_items: [%{id: "tear_off", label: %{en: "Remove existing roof", es: "Retirar techo"}, required: true}],
      site_measurements: [%{id: "area", label: %{en: "Roof area", es: "Area de techo"}, unit: "sqft"}],
      exclusions: [%{id: "truss", label: %{en: "Truss redesign excluded", es: "Redisenio excluido"}}],
      permit_triggers: ["Full roof covering replacement triggers municipal building permit."],
      homeowner_decisions: ["Confirm underlayment class and ridge ventilation before bidding."]
    }

    assert OHQS.validate_five_module_pack(pack).valid

    bad_pack = %{pack | exclusions: [], permit_triggers: ["Fee " <> "$" <> "250 required"]}
    res = OHQS.validate_five_module_pack(bad_pack)
    refute res.valid
    assert length(res.issues) >= 2
  end

  test "validate_city_overlay enforces official URLs, status, and legal disclaimer" do
    overlay = %{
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
    }

    assert OHQS.validate_city_overlay(overlay).valid

    # Official City of Davenport municipal portal also allowed
    ia_overlay = %{
      overlay
      | overlay_id: "ia-davenport__building-and-trade-permit-exemptions",
        city: "Davenport",
        state: "IA",
        source_urls: ["https://www.davenportiowa.com/our_community/building_land_development/what_does_does_not_requires_a_permit__"],
        verbatim_quotes: [
          %{
            source_url: "https://www.davenportiowa.com/our_community/building_land_development/what_does_does_not_requires_a_permit__",
            excerpt: "General building improvements require permits."
          }
        ]
    }

    assert OHQS.validate_city_overlay(ia_overlay).valid

    bad_overlay = %{
      overlay
      | status: "in_audit",
        disclaimer: "Summary only.",
        source_urls: ["https://example.com/not-official"]
    }

    res = OHQS.validate_city_overlay(bad_overlay)
    refute res.valid
    assert length(res.issues) >= 3
  end
end
