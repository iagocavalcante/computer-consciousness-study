import OrganismFormal.Model
import OrganismFormal.Proofs
import OrganismFormal.IIT

open OrganismFormal
open OrganismFormal.IIT

private def parseDir : String → Option Dir
  | "north" => some .north
  | "south" => some .south
  | "east"  => some .east
  | "west"  => some .west
  | _       => none

private def formatDir : Dir → String
  | .north => "north"
  | .south => "south"
  | .east  => "east"
  | .west  => "west"

private def formatAction : Action → String
  | .eat    => "eat"
  | .rest   => "rest"
  | .move d => formatDir d

private def parsePos (s : String) : Option Pos :=
  match s.splitOn "," with
  | [xs, ys] =>
    match xs.toInt?, ys.toInt? with
    | some x, some y => some (x, y)
    | _, _ => none
  | _ => none

private def formatPos (p : Pos) : String :=
  s!"{p.1},{p.2}"

private def parsePosList (s : String) : Option (List Pos) :=
  if s == "-" || s.isEmpty then some []
  else (s.splitOn ";").mapM parsePos

private def formatPosList (ps : List Pos) : String :=
  if ps.isEmpty then "-"
  else String.intercalate ";" (ps.map formatPos)

private def parseKind : String → Option StimulusKind
  | "hunger"  => some .hunger
  | "fear"    => some .fear
  | "boredom" => some .boredom
  | "food"    => some .food
  | "hazard"  => some .hazard
  | _         => none

private def parseStimulus (s : String) : Option Stimulus :=
  match s.splitOn ":" with
  | [ks, sals, ds, cs] =>
    match parseKind ks, sals.toInt? with
    | some k, some sal =>
      let d := if ds == "-" then none else parseDir ds
      let c := if cs == "-" then none else parsePos cs
      some { kind := k, salience := sal, dir := d, cell := c }
    | _, _ => none
  | _ => none

private def parseStimuli (s : String) : Option (List Stimulus) :=
  if s == "-" || s.isEmpty then some []
  else (s.splitOn ";").mapM parseStimulus

private def parseMode : String → Option WorkspaceMode
  | "enabled"  => some .enabled
  | "disabled" => some .disabled
  | _          => none

private def parseBool : String → Option Bool
  | "true"  => some true
  | "false" => some false
  | _       => none

private def optToExcept (msg : String) : Option α → Except String α
  | some v => .ok v
  | none   => .error msg

private def evalLine (line : String) : Except String String := do
  let fields := line.splitOn "\t"
  match fields with
  | [mS, thrS, capS, wS, hS, posS, fhS, visS, wmS, stimS, winS] =>
    let mode     ← optToExcept s!"bad mode: {mS}" (parseMode mS)
    let thr      ← optToExcept s!"bad threshold: {thrS}" thrS.toInt?
    let cap      ← optToExcept s!"bad wm_cap: {capS}" capS.toNat?
    let width    ← optToExcept s!"bad width: {wS}" wS.toInt?
    let height   ← optToExcept s!"bad height: {hS}" hS.toInt?
    let pos      ← optToExcept s!"bad pos: {posS}" (parsePos posS)
    let foodHere ← optToExcept s!"bad food_here: {fhS}" (parseBool fhS)
    let visited  ← optToExcept s!"bad visited: {visS}" (parsePosList visS)
    let wm       ← optToExcept s!"bad wm: {wmS}" (parsePosList wmS)
    let stimuli  ← optToExcept s!"bad stimuli: {stimS}" (parseStimuli stimS)
    let winner   ←
      if winS == "-" then Except.ok none
      else optToExcept s!"bad winner: {winS}" ((parseStimulus winS).map some)
    let grid : Grid := { width := width, height := height }
    let b := broadcast mode thr stimuli winner
    let nextWm := updateWorkingMemory mode cap wm b
    let action := motorDecide grid pos foodHere visited nextWm b
    let ignStr := if b.ignited then "true" else "false"
    return s!"{ignStr}\t{b.conscious.length}\t{formatPosList nextWm}\t{formatAction action}"
  | _ =>
    Except.error s!"expected 11 tab-separated fields, got {fields.length}"

private def runIitCheck : IO UInt32 := do
  let stdout ← IO.getStdout
  stdout.putStrLn s!"feedforwardCopy2\t{phi feedforwardCopy2}"
  stdout.putStrLn s!"recurrentCopyLoop2\t{phi recurrentCopyLoop2}"
  stdout.putStrLn s!"recurrentXorRing3\t{phi recurrentXorRing3}"
  return 0

def main (args : List String) : IO UInt32 := do
  if args == ["--iit"] then
    return ← runIitCheck
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  let stderr ← IO.getStderr
  let mut lineNum : Nat := 0
  let mut failed : Bool := false
  while true do
    let line ← stdin.getLine
    if line.isEmpty then
      break
    lineNum := lineNum + 1
    let trimmed := line.trimAsciiEnd.toString
    if trimmed.isEmpty then
      continue
    match evalLine trimmed with
    | .ok out =>
      stdout.putStrLn out
    | .error err =>
      stderr.putStrLn s!"line {lineNum}: {err}"
      failed := true
  return if failed then 1 else 0
