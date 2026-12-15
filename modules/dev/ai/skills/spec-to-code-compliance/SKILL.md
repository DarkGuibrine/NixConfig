---
name: spec-to-code-compliance
description: "Audita formalmente uma especificacao, PRD, RFC ou whitepaper item a item contra a implementacao real. Use quando verificar aderencia estrita codigo vs documento. NÃO use para code review geral de estilo."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Spec-to-Code Compliance Matrix

## Protocol (Trail of Bits Style)
1. **Extract Atomic Requirements:** Number every MUST/SHOULD requirement, invariant, and state transition from the spec/PRD/RFC.
2. **Trace Code Paths:** Map each requirement ID to concrete `file:line` implementation and test coverage.
3. **Classify Every Item:**
   - `Compliant`: Implemented and tested as specified.
   - `Missing`: Specified but absent in code.
   - `Contradicts`: Code violates spec invariant/edge case.
   - `Undocumented`: Significant side effect or behavior in code absent from spec.
4. **Output:** Structured compliance table + prioritized remediation list.
