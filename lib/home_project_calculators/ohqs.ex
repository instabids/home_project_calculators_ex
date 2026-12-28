defmodule HomeProjectCalculators.OHQS do
  @moduledoc """
  Zero-dependency offline validators and RFC 0001 conditional branching evaluator for
  Open Home Quote Standard (OHQS) v1.9.0 bilingual forms, 5-module trade packs, and
  municipal permit overlays.

  Strictly physical scope and dated public-record references only — zero invented dollar prices.
  """

  @answer_types MapSet.new(["single_select", "multi_select", "number", "text", "boolean", "date"])
  @when_ops MapSet.new(["equals", "in", "not_in"])
  @official_exact_hosts MapSet.new(["flrules.org", "www.davenportiowa.com"])
  @iso_date_re ~r/^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/
  @dollar_re ~r/\$\d/

  @type issue :: %{path: String.t(), message: String.t()}
  @type validation_result :: %{valid: boolean(), issues: [issue()]}

  @doc "Evaluates RFC 0001 conditional `when` branching rules and returns visible questions."
  @spec visible_questions(map(), map()) :: [map()]
  def visible_questions(%{questions: questions}, answers)
      when is_list(questions) and is_map(answers) do
    Enum.filter(questions, fn q ->
      case Map.get(q, :when) do
        nil -> true
        rule -> evaluate_when(rule, answers)
      end
    end)
  end

  @doc "Validates an OHQS v1.9.0 bilingual form map offline."
  @spec validate_form(map()) :: validation_result()
  def validate_form(form) when is_map(form) do
    issues =
      []
      |> require_eq(Map.get(form, :schema_version), "1.0.0", "schema_version", "Expected schema_version 1.0.0")
      |> require_non_blank(Map.get(form, :form_id), "form_id", "form_id is required")
      |> require_eq(Map.get(form, :license), "CC-BY-4.0", "license", "License must be CC-BY-4.0")
      |> require_iso_date(Map.get(form, :updated_on), "updated_on")
      |> validate_trade(Map.get(form, :trade))
      |> validate_localized(Map.get(form, :title), "title")
      |> validate_questions(Map.get(form, :questions))

    result(issues)
  end

  @doc "Validates an OHQS v1.9.0 5-module trade pack map offline."
  @spec validate_five_module_pack(map()) :: validation_result()
  def validate_five_module_pack(pack) when is_map(pack) do
    issues =
      []
      |> require_eq(Map.get(pack, :schema_version), "1.0.0", "schema_version", "Expected schema_version 1.0.0")
      |> require_non_blank(Map.get(pack, :trade_slug), "trade_slug", "trade_slug is required")
      |> require_eq(Map.get(pack, :license), "CC-BY-4.0", "license", "License must be CC-BY-4.0")
      |> require_iso_date(Map.get(pack, :updated_on), "updated_on")
      |> validate_scope_items(Map.get(pack, :scope_items))
      |> validate_measurements(Map.get(pack, :site_measurements))
      |> validate_exclusions(Map.get(pack, :exclusions))
      |> validate_text_list(Map.get(pack, :permit_triggers), "permit_triggers", "Module 4 (permit_triggers)")
      |> validate_text_list(Map.get(pack, :homeowner_decisions), "homeowner_decisions", "Module 5 (homeowner_decisions)")

    result(issues)
  end

  @doc "Validates an OHQS v1.9.0 municipal city overlay map offline."
  @spec validate_city_overlay(map()) :: validation_result()
  def validate_city_overlay(overlay) when is_map(overlay) do
    issues =
      []
      |> require_eq(Map.get(overlay, :schema_version), "1.0.0", "schema_version", "Expected schema_version 1.0.0")
      |> require_non_blank(Map.get(overlay, :overlay_id), "overlay_id", "overlay_id is required")
      |> require_non_blank(Map.get(overlay, :city), "city", "city is required")
      |> validate_state_code(Map.get(overlay, :state))
      |> require_non_blank(Map.get(overlay, :trade_slug), "trade_slug", "trade_slug is required")
      |> validate_overlay_status(Map.get(overlay, :status))
      |> require_eq(Map.get(overlay, :license), "CC-BY-4.0", "license", "License must be CC-BY-4.0")
      |> require_iso_date(Map.get(overlay, :retrieved_on), "retrieved_on")
      |> validate_disclaimer(Map.get(overlay, :disclaimer))
      |> validate_source_urls(Map.get(overlay, :source_urls))
      |> validate_quotes(Map.get(overlay, :verbatim_quotes))

    result(issues)
  end

  # --- Internal Helpers ---

  defp result(issues) do
    ordered = Enum.reverse(issues)
    %{valid: ordered == [], issues: ordered}
  end

  defp add(issues, path, message), do: [%{path: path, message: message} | issues]

  defp blank?(val), do: not is_binary(val) or String.trim(val) == ""
  defp has_dollar?(val), do: is_binary(val) and Regex.match?(@dollar_re, val)

  defp require_eq(issues, val, expected, _path, _msg) when val == expected, do: issues
  defp require_eq(issues, _val, _expected, path, msg), do: add(issues, path, msg)

  defp require_non_blank(issues, val, path, msg) do
    if blank?(val), do: add(issues, path, msg), else: issues
  end

  defp require_iso_date(issues, val, path) do
    if is_binary(val) and Regex.match?(@iso_date_re, val) do
      issues
    else
      add(issues, path, "#{path} must use YYYY-MM-DD format")
    end
  end

  defp validate_trade(issues, trade) when is_map(trade) do
    issues
    |> require_non_blank(Map.get(trade, :slug), "trade.slug", "trade.slug is required")
    |> require_non_blank(Map.get(trade, :category), "trade.category", "trade.category is required")
    |> validate_localized(Map.get(trade, :label), "trade.label")
  end

  defp validate_trade(issues, _), do: add(issues, "trade", "trade map is required")

  defp validate_localized(issues, %{en: en, es: es}, path) do
    issues = if blank?(en), do: add(issues, "#{path}.en", "English text is required"), else: issues
    issues = if blank?(es), do: add(issues, "#{path}.es", "Spanish text is required"), else: issues

    if has_dollar?(en) or has_dollar?(es) do
      add(issues, path, "Dollar price figures are disallowed in OHQS scope text")
    else
      issues
    end
  end

  defp validate_localized(issues, _, path),
    do: add(issues, path, "Bilingual map with :en and :es keys is required")

  defp validate_questions(issues, questions) when is_list(questions) and length(questions) > 0 do
    {issues, _seen, _prev} =
      questions
      |> Enum.with_index()
      |> Enum.reduce({issues, MapSet.new(), -1}, fn {q, idx}, {acc, seen, prev_order} ->
        qpath = "questions[#{idx}]"
        qid = Map.get(q, :id)
        order = Map.get(q, :order)
        atype = Map.get(q, :answer_type)

        acc =
          cond do
            blank?(qid) -> add(acc, "#{qpath}.id", "Question id is required")
            MapSet.member?(seen, qid) -> add(acc, "#{qpath}.id", "Duplicate question id: #{qid}")
            true -> acc
          end

        acc =
          if is_integer(order) and order > prev_order do
            acc
          else
            add(acc, "#{qpath}.order", "Question order must be strictly ascending")
          end

        acc =
          if is_binary(atype) and MapSet.member?(@answer_types, atype) do
            acc
          else
            add(acc, "#{qpath}.answer_type", "Unsupported answer_type: #{inspect(atype)}")
          end

        acc = validate_localized(acc, Map.get(q, :prompt), "#{qpath}.prompt")

        options = Map.get(q, :options, [])

        acc =
          if atype in ["single_select", "multi_select"] and (not is_list(options) or options == []) do
            add(acc, "#{qpath}.options", "Select questions require at least one option")
          else
            acc
          end

        acc =
          if is_list(options) do
            options
            |> Enum.with_index()
            |> Enum.reduce(acc, fn {opt, oidx}, oacc ->
              oacc
              |> require_non_blank(Map.get(opt, :value), "#{qpath}.options[#{oidx}].value", "Option value is required")
              |> validate_localized(Map.get(opt, :label), "#{qpath}.options[#{oidx}].label")
            end)
          else
            acc
          end

        acc =
          case Map.get(q, :when) do
            nil ->
              acc

            rule when is_map(rule) ->
              ref_id = Map.get(rule, :question_id)
              op = Map.get(rule, :op)
              vals = Map.get(rule, :values)

              acc =
                if is_binary(ref_id) and MapSet.member?(seen, ref_id) do
                  acc
                else
                  add(acc, "#{qpath}.when.question_id", "RFC 0001 violation: when.question_id must reference an earlier question")
                end

              acc =
                if is_binary(op) and MapSet.member?(@when_ops, op) do
                  acc
                else
                  add(acc, "#{qpath}.when.op", "Unsupported when operator: #{inspect(op)}")
                end

              if is_list(vals) and vals != [] do
                acc
              else
                add(acc, "#{qpath}.when.values", "when.values must be non-empty")
              end

            _ ->
              add(acc, "#{qpath}.when", "when must be a map")
          end

        next_seen = if blank?(qid), do: seen, else: MapSet.put(seen, qid)
        next_order = if is_integer(order), do: order, else: prev_order
        {acc, next_seen, next_order}
      end)

    issues
  end

  defp validate_questions(issues, _), do: add(issues, "questions", "At least one question is required")

  defp evaluate_when(%{question_id: qid, op: op, values: vals}, answers) when is_list(vals) do
    case Map.fetch(answers, qid) do
      {:ok, ans} ->
        case op do
          "equals" -> vals != [] and ans == hd(vals)
          "in" -> ans in vals
          "not_in" -> ans not in vals
          _ -> false
        end

      :error ->
        false
    end
  end

  defp evaluate_when(_, _), do: false

  defp validate_scope_items(issues, items) when is_list(items) and items != [] do
    items
    |> Enum.with_index()
    |> Enum.reduce(issues, fn {item, i}, acc ->
      acc
      |> require_non_blank(Map.get(item, :id), "scope_items[#{i}].id", "Scope item id is required")
      |> validate_localized(Map.get(item, :label), "scope_items[#{i}].label")
    end)
  end

  defp validate_scope_items(issues, _),
    do: add(issues, "scope_items", "Module 1 (scope_items) must be non-empty")

  defp validate_measurements(issues, items) when is_list(items) and items != [] do
    items
    |> Enum.with_index()
    |> Enum.reduce(issues, fn {item, i}, acc ->
      acc
      |> require_non_blank(Map.get(item, :unit), "site_measurements[#{i}].unit", "Measurement unit is required")
      |> validate_localized(Map.get(item, :label), "site_measurements[#{i}].label")
    end)
  end

  defp validate_measurements(issues, _),
    do: add(issues, "site_measurements", "Module 2 (site_measurements) must be non-empty")

  defp validate_exclusions(issues, items) when is_list(items) and items != [] do
    items
    |> Enum.with_index()
    |> Enum.reduce(issues, fn {item, i}, acc ->
      validate_localized(acc, Map.get(item, :label), "exclusions[#{i}].label")
    end)
  end

  defp validate_exclusions(issues, _),
    do: add(issues, "exclusions", "Module 3 (exclusions) must be non-empty")

  defp validate_text_list(issues, items, path, _label) when is_list(items) and items != [] do
    items
    |> Enum.with_index()
    |> Enum.reduce(issues, fn {txt, i}, acc ->
      if blank?(txt) or has_dollar?(txt) do
        add(acc, "#{path}[#{i}]", "Item must be non-empty and contain no dollar price figures")
      else
        acc
      end
    end)
  end

  defp validate_text_list(issues, _, path, label),
    do: add(issues, path, "#{label} must be non-empty")

  defp validate_state_code(issues, st) do
    if is_binary(st) and Regex.match?(~r/^[A-Z]{2}$/, st) do
      issues
    else
      add(issues, "state", "state must be a 2-letter uppercase US postal code")
    end
  end

  defp validate_overlay_status(issues, status) do
    if blank?(status) or status in ["draft", "in_audit"] do
      add(issues, "status", "City overlay status must be published/live, not draft or in_audit")
    else
      issues
    end
  end

  defp validate_disclaimer(issues, disc) do
    cond do
      blank?(disc) ->
        add(issues, "disclaimer", "disclaimer is required")

      not String.contains?(String.downcase(disc), "not legal advice") ->
        add(issues, "disclaimer", "City overlay disclaimer must include 'not legal advice'")

      has_dollar?(disc) ->
        add(issues, "disclaimer", "Dollar price figures are disallowed in overlay disclaimer")

      true ->
        issues
    end
  end

  defp official_url?(url) when is_binary(url) do
    uri = URI.parse(url)
    host = String.downcase(uri.host || "")

    uri.scheme == "https" and host != "" and
      (String.ends_with?(host, ".gov") or
         String.ends_with?(host, ".fl.us") or
         String.ends_with?(host, ".us") or
         MapSet.member?(@official_exact_hosts, host))
  end

  defp official_url?(_), do: false

  defp validate_source_urls(issues, urls) when is_list(urls) and urls != [] do
    urls
    |> Enum.with_index()
    |> Enum.reduce(issues, fn {u, i}, acc ->
      if official_url?(u) do
        acc
      else
        add(acc, "source_urls[#{i}]", "Source URL must use https:// on an official municipal/government host")
      end
    end)
  end

  defp validate_source_urls(issues, _),
    do: add(issues, "source_urls", "At least one official public-record URL is required")

  defp validate_quotes(issues, quotes) when is_list(quotes) and quotes != [] do
    quotes
    |> Enum.with_index()
    |> Enum.reduce(issues, fn {q, i}, acc ->
      url = Map.get(q, :source_url)
      excerpt = Map.get(q, :excerpt)

      acc =
        if official_url?(url) do
          acc
        else
          add(acc, "verbatim_quotes[#{i}].source_url", "Quote source_url must be an official https:// municipal/government host")
        end

      if blank?(excerpt) or has_dollar?(excerpt) do
        add(acc, "verbatim_quotes[#{i}].excerpt", "Quote excerpt must be non-empty and contain no dollar price figures")
      else
        acc
      end
    end)
  end

  defp validate_quotes(issues, _),
    do: add(issues, "verbatim_quotes", "At least one verbatim public-record excerpt is required")
end
