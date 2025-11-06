# Filter DSL Specification — Datanet

## 1. Purpose
The Filter DSL defines a declarative, portable way to express dataset subset logic (predicates) consistently across charts, statistics, correlation computations, exports, and saved searches. It is independent of UI implementation and converts deterministically to SQL WHERE clauses (via Drift) or other backends in future.

## 2. Design goals
- Declarative: UI builds predicates without manual SQL.
- Composable: Nested AND/OR groups, comparisons, ranges, sets.
- Safe: Prevent SQL injection by structured representation.
- Extensible: Allow future operators (regex, fuzzy, geo) without breaking existing filters.
- Serializable: JSON form stored in `filters` table for saved searches.
- Portable: Same model can support alternative backends (e.g., remote service) later.

## 3. Core concepts
- Predicate: Basic condition on a column.
- Group: Logical combination (AND/OR) of predicates or other groups.
- Operator: Comparison or set membership action.
- Value: Typed literal or list.
- Mode: Inclusion semantics; future: EXCLUDE blocks.

## 4. Supported operators (v1)
| Operator | Description | Applies to |
|----------|-------------|-----------|
| eq | Equals | all scalar types |
| ne | Not equals | all scalar types |
| lt | Less than | numeric, datetime |
| lte | Less than or equal | numeric, datetime |
| gt | Greater than | numeric, datetime |
| gte | Greater than or equal | numeric, datetime |
| between | Inclusive range (min/max) | numeric, datetime |
| in | Value in set | all scalar types |
| not_in | Value not in set | all scalar types |
| like | Substring match (case-insensitive) | text |
| is_null | Null value | any |
| not_null | Non-null value | any |

Future (not v1): regex, starts_with, ends_with, contains_all, contains_any.

## 5. Group logic
- Each group has: `logic` = "AND" | "OR".
- Evaluation order: depth-first; no precedence beyond explicit grouping.
- Empty group evaluates to TRUE (neutral element) — avoids accidental exclusion when UI starts with an empty builder.

## 6. JSON representation
```
{
  "logic": "AND",
  "children": [
    { "type": "predicate", "column": "status", "op": "in", "value": ["Open","Closed"] },
    { "type": "predicate", "column": "age", "op": "between", "value": {"min": 10, "max": 50} },
    { "type": "group", "logic": "OR", "children": [
        { "type": "predicate", "column": "priority", "op": "eq", "value": "High" },
        { "type": "predicate", "column": "priority", "op": "eq", "value": "Medium" }
    ] }
  ]
}
```

## 7. SQL translation rules
- Map columns to quoted identifiers.
- Operators mapping:
  - eq: `column = ?`
  - ne: `column <> ?`
  - lt/lte/gt/gte: `column <|<=|>|>= ?`
  - between: `column BETWEEN ? AND ?`
  - in/not_in: `column [NOT] IN (?,...,?)` (empty IN set reduces to FALSE / NOT IN empty reduces to TRUE)
  - like: `LOWER(column) LIKE LOWER('%value%')` with parameter binding
  - is_null/not_null: `column IS [NOT] NULL`
- Groups: join child clauses with `AND` or `OR` inside parentheses.
- Null handling: comparisons with NULL excluded; `IS NULL` / `IS NOT NULL` explicit.
- Parameter binding preserves types (int, double, string, datetime epoch/string).

## 8. Validation
- Column existence check against dataset schema.
- Operator compatibility with column type.
- For BETWEEN: ensure min <= max; numeric/datetime only.
- For IN sets: non-empty; all values of compatible type.
- LIKE: only text columns.
- Prevent degenerate filters (always false) early if user chooses contradictory numeric ranges (e.g., min > max) or empty IN list (warn user).

## 9. Execution flow
1. UI builds JSON structure.
2. DSL validator runs; returns errors or normalized form.
3. Translator builds parameterized Drift query segment (WHERE clause + value list).
4. Query Planner composes final SELECT with projections and ORDER/LIMIT.
5. Charts/stats/correlations use the same WHERE fragment.

## 10. Extensibility
- New operators: add mapping spec + validator rule + translator case.
- Negation groups: future support for NOT wrapping a group.
- Saved searches: store JSON plus metadata (name, created_at); restore by deserializing and re-validating.
- Versioning: include optional `$dsl_version` at root to manage evolution.

## 11. Performance considerations
- Short-circuit evaluation: Chart layer may pre-check group with impossible predicate (e.g., IN [] → skip query).
- Caching: Hash canonical JSON; cache compiled SQL + bound parameter types.
- Reuse prepared statements for identical filter hashes.

## 12. Error handling
- Validation errors surfaced with structured messages per predicate (`column`, `op`, `issue`).
- Translation errors (unexpected operator) logged internally; user shown generic message.
- Fallback: If DSL fails, system can run unfiltered query (with warning) or block action depending on severity.

## 13. Examples
### 13.1 Simple equality
```
{"logic":"AND","children":[{"type":"predicate","column":"country","op":"eq","value":"USA"}]}
```
SQL: `(country = ?)` params: [`USA`]

### 13.2 Combined numeric & categorical
```
{"logic":"AND","children":[
 {"type":"predicate","column":"amount","op":"gt","value":1000},
 {"type":"predicate","column":"segment","op":"in","value":["Retail","SMB"]}
]}
```
SQL: `(amount > ?) AND (segment IN (?,?))` params: [1000, "Retail", "SMB"]

### 13.3 Nested OR group
```
{"logic":"AND","children":[
 {"type":"predicate","column":"age","op":"between","value":{"min":25,"max":40}},
 {"type":"group","logic":"OR","children":[
   {"type":"predicate","column":"tier","op":"eq","value":"Gold"},
   {"type":"predicate","column":"tier","op":"eq","value":"Platinum"}
 ]}
]}
```
SQL: `(age BETWEEN ? AND ?) AND ((tier = ?) OR (tier = ?))` params: [25,40,"Gold","Platinum"]

## 14. Drift integration sketch
Pseudo-code (conceptual):
```
WhereFragment compile(Group root) {
  if (root.children.isEmpty) return WhereFragment(sql: '1=1', params: []);
  final clauses = <String>[];
  final params = <dynamic>[];
  for (child in root.children) {
    if (child.type == 'predicate') {
      final c = translatePredicate(child, params);
      clauses.add(c);
    } else if (child.type == 'group') {
      final g = compile(child);
      clauses.add('(' + g.sql + ')');
      params.addAll(g.params);
    }
  }
  return WhereFragment(sql: clauses.join(' ${root.logic} '), params: params);
}
```

## 15. Versioning & governance
- Initial version: `"$dsl_version": 1` optional.
- Changes tracked in CHANGELOG; migration tool upgrades JSON if structure evolves.

## 16. Testing strategy
- Unit: predicate validation, translation mapping.
- Property: random predicate trees vs. regenerated SQL round-trip.
- Golden: sample filters saved & restored integrity check.
- Performance: hashing + prepared statement reuse under rapid filter changes (linked brushing).

## 17. Appendix: canonicalization rules
- Sort IN list values for hashing (unless order meaningful later).
- Normalize whitespace and case in operators (store lowercase).
- Remove redundant nested empty groups.

---
Reference: Mentioned in `ARCHITECTURE.md` (Cross‑filtering design & Code generalization) and `SRS.md` under filtering requirements. Add to README Further Reading for discoverability.
