import Lean.Replay
open Lean
unsafe def main (args : List String) : IO Unit := do
  initSearchPath (← findSysroot)
  for name in (args.filter (· != "--fresh")).map String.toName do
    let m ← findOLean name
    let parts ← readModuleDataParts #[m]
    if h : parts.size = 0 then throw <| IO.userError "missing" else
    let (mod, _) := parts[0]
    let (_, s) ← importModulesCore mod.imports |>.run
    let env ← finalizeImport s mod.imports {} 0 false false (isModule := true)
    let mut news := {}
    for n in mod.constNames, ci in mod.constants do
      news := news.insert n ci
    discard <| env.toKernelEnv.replay news
    IO.println s!"{name} replayed {mod.constNames.size}"
  if args.contains "--fresh" then
    Lean.withImportModules #[{module := `Check}, {module := `Adaptive}] {} fun env => do
      discard <| (← mkEmptyEnvironment).toKernelEnv.replay env.constants.map₁
      IO.println "Check (including Sharp) and Adaptive (including Repair) fresh replay passed"
