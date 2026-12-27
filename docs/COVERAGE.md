# COVERAGE (generated – do not edit by hand)

Status: NOT YET IMPLEMENTED (TARGET.md section 13, item 2).

Purpose: link passing V2 runs to the C++ files they prove, so tools/progress can promote files to STATE-VERIFIED.

Design:
1. game-run records every executed Blood function carrying a `// port of: src/<file>::<Function>` comment
   (counter per function, written to /tmp/coverage_<save>_<days>.txt).
2. tools/progress merges coverage from all PASSING V2 runs only.
3. Per C++ file: covered functions / ported functions / total functions (from docs/ast).
4. Promotion rule: see docs/DEFINITION_OF_DONE.md (STATE-VERIFIED).

Generated table format:
| C++ file | functions total | ported | executed in passing V2 runs | status |
