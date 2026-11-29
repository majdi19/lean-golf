import Lean
import LeanGolf.Allowlist

namespace Golfcheck

open Lean Parser

private def bannedTokens : Array String := #[
  "sorry", "admit", "native_decide", "Lean.ofReduceBool", "ofReduceBool",
  "axiom", "opaque", "macro", "macro_rules", "syntax", "notation", "infix",
  "infixl", "infixr", "prefix", "postfix", "elab", "elab_rules",
  "run_cmd", "run_tac", "run_elab", "run_meta", "by_elab", "include_str",
  "#eval", "#exit", "set_option",
  "attribute", "@[", "implemented_by", "extern", "csimp", "unsafe", "partial",
  "namespace", "section", "open", "variable", "universe"
]

private partial def bannedToken? : Syntax → Option String
  | .node _ _ args => args.findSome? bannedToken?
  | .atom _ text => if bannedTokens.contains text then some text else none
  | .ident _ _ name _ =>
    let text := (name.replacePrefix `_root_ .anonymous).toString
    if bannedTokens.contains text then some text else none
  | .missing => none

private def rejectTokens (stx : Syntax) : IO Unit := do
  if let some token := bannedToken? stx then
    throw <| IO.userError s!"banned token {token}"

/-- Second layer behind the kind allowlist: identifiers and atoms that name code
    evaluation, unsafe casts, or the `IO` monads. -/
private def bannedNameParts : Array String := #[
  "IO", "EIO", "BaseIO", "EStateM", "RealWorld", "reduceBool", "ofReduceBool",
  "evalExpr", "evalTerm", "evalConst", "evalConstCheck", "implementedBy"
]

private def bannedAtoms : Array String := #[
  "eval%", "decide!", "plausible", "slim_check", "bv_decide", "bv_omega", "polyrith",
  "native", "#eval", "#print", "include_str", "load_file"
]

private partial def bannedNamePart? : Syntax → Option String
  | .node _ _ args => args.findSome? bannedNamePart?
  | .atom _ text =>
    if bannedAtoms.contains text || text.startsWith "unsafe" then some text else none
  | .ident _ _ name _ =>
    name.components.findSome? fun part =>
      let text := part.toString
      if bannedNameParts.contains text || text.startsWith "unsafe" then some text else none
  | .missing => none

-- Tactic configuration terms are evaluated: some Mathlib and Aesop options use `Meta.evalExpr'`,
-- `decide +native` runs compiled code and `grind +suggestions` consults suggestion engines.
-- Only `+option` switches named here may appear; the corpus uses `decide +kernel` only.
private def configItemKinds : Array String := #["posConfigItem", "negConfigItem", "valConfigItem", "config"]
private def allowedConfigOptions : Array Name := #[`kernel]

private def configItemIssue? (kind : Name) (args : Array Syntax) : Option String :=
  match kind with
  | .str _ last =>
    if !configItemKinds.contains last then none else
    -- `+x`, `-x` and `(x := v)` carry the option name second; `(config := v)` does not.
    let option := if last != "config" && args.size ≥ 2 then args[1]!.getId else `config
    if last == "posConfigItem" && allowedConfigOptions.contains option then none
    else some s!"config option {option} is not allowed (see SECURITY.md)"
  | _ => none

/-- Reject the first syntax node whose kind is not in `allowedKinds`. This runs before
    anything in the submission is elaborated, so no submitted elaborator, tactic or macro runs. -/
private partial def disallowedSyntax? : Syntax → Option String
  | .node _ kind args =>
    (configItemIssue? kind args).orElse fun _ =>
      if allowedKinds.contains kind.toString then args.findSome? disallowedSyntax?
      else some s!"syntax {kind} is not allowed (see SECURITY.md)"
  | _ => none

def checkAllowedSyntax (stx : Syntax) : IO Unit := do
  if let some reason := disallowedSyntax? stx then
    throw <| IO.userError reason
  if let some part := bannedNamePart? stx then
    throw <| IO.userError s!"banned name {part}"

def checkSyntaxErrors (messages : MessageLog) : IO Unit := do
  if let some msg := messages.toList.find? (·.severity == .error) then
    throw <| IO.userError s!"line {msg.pos.line}, column {msg.pos.column}: {(← msg.data.toString).trimAscii}"

def plainHeader (input : InputContext) (allowed : List String) :
    IO (Array Import × ModuleParserState × Nat) := do
  let (header, state, messages) ← parseHeader input
  checkSyntaxErrors messages
  unless header.raw[0].isNone && header.raw[1].isNone do
    throw <| IO.userError "module and prelude headers are forbidden"
  for entry in header.raw[2].getArgs do
    let `(Module.import| import $name) := entry
      | throw <| IO.userError "expected a plain import"
    unless allowed.contains name.getId.toString do
      throw <| IO.userError s!"unapproved import {name.getId}"
  return (Elab.HeaderSyntax.imports header, state, header.raw.getTailPos?.getD 0 |>.byteIdx)

def parserContext (state : Elab.Command.State) : ParserModuleContext :=
  let scope := state.scopes.head!
  { env := state.env, options := scope.opts,
    currNamespace := scope.currNamespace, openDecls := scope.openDecls }

def elaborateContext (env : Environment) (preamble : String) (opts : Options) :
    IO Elab.Command.State := do
  let commandState := Elab.Command.mkState env {} opts
  if preamble.isEmpty then return commandState
  let trusted ← Elab.IO.processCommands (mkInputContext preamble "PacketContext.lean")
    {} commandState
  checkSyntaxErrors trusted.commandState.messages
  return trusted.commandState

private partial def nodeKinds (stx : Syntax) (seen : NameSet) : NameSet :=
  match stx with
  | .node _ kind args => args.foldl (fun acc child => nodeKinds child acc) (seen.insert kind)
  | _ => seen

/-- Inspect a single submission command without expanding macros or elaborating it. -/
def parsedKinds (input : InputContext) (ctx : ParserModuleContext)
    (state : ModuleParserState) : IO (List String) := do
  let (command, state, msgs) := parseCommand input ctx state {}
  checkSyntaxErrors msgs
  let (next, _, msgs) := parseCommand input ctx state msgs
  checkSyntaxErrors msgs
  unless next.isOfKind ``Command.eoi do
    throw <| IO.userError "expected a single command"
  return ((nodeKinds command {}).toList.map Name.toString).mergeSort

def checkedProofOffset (input : InputContext) (ctx : ParserModuleContext)
    (state : ModuleParserState) (expectedName : String) : IO Nat := do
  let (command, state, messages) := parseCommand input ctx state {}
  rejectTokens command
  checkSyntaxErrors messages
  let theoremStx := command[1]
  unless command.isOfKind ``Command.declaration && theoremStx.isOfKind ``Command.theorem &&
      command[0].getArgs.all Syntax.isNone do
    throw <| IO.userError "expected one plain theorem declaration"
  let name := theoremStx[1][0].getId
  let resolvedName := if name.getRoot == `_root_ then name.replacePrefix `_root_ .anonymous
    else ctx.currNamespace ++ name
  unless resolvedName.toString == expectedName do
    throw <| IO.userError s!"theorem name {name} does not match {expectedName}"
  let value := theoremStx[3]
  unless value.isOfKind ``Command.declValSimple && value[2].getArgs.all Syntax.isNone &&
      value[3].isNone do
    throw <| IO.userError "expected a theorem body after := without declaration suffixes"
  -- The whole command, statement and proof: a statement can run code while it elaborates.
  checkAllowedSyntax command
  let (next, _, messages) := parseCommand input ctx state messages
  rejectTokens next
  unless next.isOfKind ``Command.eoi do
    throw <| IO.userError "expected exactly one theorem and no other commands"
  checkSyntaxErrors messages
  let some offset := value[0].getTailPos?
    | throw <| IO.userError "missing := proof separator"
  return offset.byteIdx

-- Only trusted imports and packet context are elaborated here.
unsafe def proofLayout (source expectedName preamble : String) (allowed : List String) :
    IO (Nat × Nat) := do
  let input := mkInputContext source "Submission.lean"
  let (imports, state, headerEnd) ← plainHeader input allowed
  enableInitializersExecution
  let opts := maxHeartbeats.set {} 0
  let env ← importModules imports opts (loadExts := true)
  let context ← elaborateContext env preamble opts
  return (headerEnd, ← checkedProofOffset input (parserContext context) state expectedName)

end Golfcheck
