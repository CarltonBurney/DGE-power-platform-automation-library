// Paste into Advanced Editor; create text parameter AssessmentCsvPath first.
// Local demo CSV only. For production substitute a secured approved source.
let
    Source = Csv.Document(File.Contents(AssessmentCsvPath), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Required = {"tenant_id","run_id","assessed_at","policy_version","control_id","track","control","critical","status","evidence_ref","note","is_synthetic"},
    Selected = Table.SelectColumns(Headers, Required),
    Typed = Table.TransformColumnTypes(Selected, {{"tenant_id", type text},{"run_id", type text},{"assessed_at", type date},{"policy_version", type text},{"control_id", type text},{"track", type text},{"control", type text},{"critical", type logical},{"status", type text},{"evidence_ref", type text},{"note", type text},{"is_synthetic", type logical}}, "en-US"),
    Invalid = Table.SelectRows(Typed, each
        [tenant_id] = null or [tenant_id] = "" or [run_id] = null or [run_id] = "" or [assessed_at] = null or [policy_version] = null or [policy_version] = "" or [control_id] = null or [control_id] = "" or [critical] = null or [is_synthetic] = null or
        not List.Contains({"posture","ai_readiness"}, [track]) or
        not List.Contains({"pass","fail","unknown","not_applicable"}, [status]) or
        (List.Contains({"pass","fail"}, [status]) and ([evidence_ref] = null or Text.Trim([evidence_ref]) = "")) or
        ([status] = "not_applicable" and ([note] = null or Text.Trim([note]) = ""))),
    Keys = Table.Group(Typed, {"tenant_id","run_id","control_id"}, {{"n", each Table.RowCount(_), Int64.Type}}),
    DuplicateKeys = Table.SelectRows(Keys, each [n] <> 1),
    Runs = Table.Group(Typed, {"tenant_id","run_id"}, {{"dates", each List.Count(List.Distinct([assessed_at])), Int64.Type},{"versions", each List.Count(List.Distinct([policy_version])), Int64.Type},{"demoFlags", each List.Count(List.Distinct([is_synthetic])), Int64.Type}}),
    InvalidRuns = Table.SelectRows(Runs, each [dates] <> 1 or [versions] <> 1 or [demoFlags] <> 1),
    Checked = if Table.RowCount(Typed) = 0 or Table.RowCount(Invalid) > 0 or Table.RowCount(DuplicateKeys) > 0 or Table.RowCount(InvalidRuns) > 0 then error "Assessment history failed validation; keep last verified snapshot." else Typed
in
    Checked
