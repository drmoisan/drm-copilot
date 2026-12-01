# Defect-class assessment (P1-T8)

Timestamp: 2026-11-30T13-31
Command: Grep of .claude/lib for mandatory [string[]] $Line, $Text, and $Lines parameter declarations; Grep for every use of Test-DocsScannerPunct in the repository
EXIT_CODE: 0
Output Summary: One declaration lacks [AllowEmptyString()] (Test-DocsScannerPunct -Text). Decision for it: NOT REACHABLE. No edit is made in P1-T9.

## Declarations found

Every other mandatory [string[]] line or text parameter under .claude/lib already carries [AllowEmptyString()]: DocsPageMarkdown.psm1, DocsReferenceMarkers.psm1 (two), DocsTomlKeys.psm1, DocsProfileSourceRoot.psm1 (after P1-T5), ProjectFileMerge.psm1 (four), ProjectFileMergeGrammar.psm1 (four), and Resolve-MergeableConflict.ps1.

| Declaration | Decision | Reason |
|---|---|---|
| Test-DocsScannerPunct -Text in .claude/lib/docs/DocsScannerCommon.psm1 | NOT REACHABLE | The function is private (no use outside DocsScannerCommon.psm1; the only other files naming it are plan and spec text). The parameter holds the punctuator texts to compare a token with, not source text, so a blank source line never reaches it. |

## Callers traced (all in DocsScannerCommon.psm1)

Each call passes a literal array of non-empty punctuator strings: @('(', '[', '{') in Get-DocsScannerMatchingClose and the argument-splitting function, @(')', ']', '}') in the same functions, @(',') for the argument boundary test, and @('+') in the concatenation test. No caller passes a variable, a source line, or an empty string, so an empty string cannot reach the parameter.

## Consequence

P1-T9 is complete with no edit: no DocsScannerCommon path is changed and DocsScannerCommon.Tests.ps1 is untouched.
