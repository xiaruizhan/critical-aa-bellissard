import Lake.Check.Compare
import Lake.Check.Axioms

/- Use Lean's own Lake comparison and axiom checks on data-only exports.
   The separate leanchecker process checks the proof terms themselves. -/
open Lean Lake.Check

def readExport (path : String) : IO LeanExport.ExportedEnv := do
  LeanExport.parseStream (.ofHandle (← IO.FS.Handle.mk path .read))

def main (args : List String) : IO Unit := do
  let [reference, candidate, target] := args
    | throw (.userError "expected reference, candidate and target name")
  let challenge ← readExport reference
  let solution ← readExport candidate
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  let primitives := #[``Nat.add, ``Nat.sub, ``Nat.mul, ``Nat.pow, ``Nat.gcd, ``Nat.div,
    ``Nat.mod, ``Nat.beq, ``Nat.ble, ``Nat.land, ``Nat.lor, ``Nat.xor, ``Nat.shiftLeft,
    ``Nat.shiftRight, ``String.ofList, ``Char.ofNat, ``List, ``eagerReduce, ``Nat,
    ``String, ``String.mk, ``Char, ``optParam, ``autoParam, ``semiOutParam, ``outParam]
  IO.ofExcept (compareAt challenge solution (#[target.toName] ++ allowed) #[] primitives)
  IO.ofExcept (checkAxioms solution #[target.toName] #[] allowed)
  IO.println "statement, definitions and axioms match"
