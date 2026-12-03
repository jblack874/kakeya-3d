import Mathlib

/-! F01: exact finite rational certificate replay for jblack874/kakeya-3d, n=8.
The analytic link between this evaluator and geometric Lebesgue volume is NOT
formalized here. The AlphaEvolve baseline is the repository's rounded grid data. -/
namespace F01

private def ins (x : ℚ) : List ℚ → List ℚ
  | [] => [x]
  | y :: ys => if x = y then y :: ys else if x < y then x :: y :: ys else y :: ins x ys

private def sortUnique (xs : List ℚ) : List ℚ := xs.foldl (fun acc x => ins x acc) []
private def grid (xs : List ℕ) : List ℚ := xs.map (fun x => (x : ℚ) / 1099511627776)
private def width : ℚ := 1 / 8
private def left (xs : List ℚ) (i : ℕ) (t : ℚ) : ℚ := xs.getD i 0 + (i : ℚ) * t / 8

private def breaks (xs : List ℚ) : List ℚ :=
  (List.range 8).flatMap (fun i =>
    (List.range 8).flatMap (fun j =>
      if i < j then
        ([-width, 0, width] : List ℚ).filterMap (fun d =>
          let t := (xs.getD j 0 - xs.getD i 0 + d) / (((i : ℚ) - (j : ℚ)) / 8)
          if 0 < t ∧ t < 1 then some t else none)
      else []))

private def sliceLength (xs : List ℚ) (t : ℚ) : ℚ :=
  let zs := sortUnique ((List.range 8).map (fun i => left xs i t))
  width + (zs.zip (zs.drop 1)).foldl (fun acc p => acc + min width (p.2 - p.1)) 0

private def area (xs ys : List ℚ) (t : ℚ) : ℚ := sliceLength xs t * sliceLength ys t
private def panel (xs ys : List ℚ) (a b : ℚ) : ℚ :=
  (b - a) * (area xs ys a + 4 * area xs ys ((a + b) / 2) + area xs ys b) / 6

private def evalVolume (x y : List ℕ) : ℚ :=
  let xs := grid x
  let ys := grid y
  let pts := sortUnique ([0, 1] ++ breaks xs ++ breaks ys)
  (pts.zip (pts.drop 1)).foldl (fun acc p => acc + panel xs ys p.1 p.2) 0

private def candidateX : List ℕ := [672236827949,582878601700,493520375451,404162149202,542952585691,453594359442,364236133193,274877906944]
private def candidateY : List ℕ := [701465512029,607434361362,513403210695,419372060028,556971358945,462940208278,368909057611,274877906944]
private def baselineX : List ℕ := [855710943490,829446661698,786647086494,730827817015,666313953925,597971185609,530903263232,470134674215]
private def baselineY : List ℕ := [771348270158,690265894928,599592754564,504111936919,408905447936,319038237130,239243283557,173627322107]

def candidateVolume : ℚ := evalVolume candidateX candidateY
def baselineVolume : ℚ := evalVolume baselineX baselineY

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem candidate_exact : candidateVolume = 6096100999798557913360565173786935737 / 48849128845095658329214909465302663168 := by
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem baseline_exact : baselineVolume = 4754896767105098705986168193928954643 / 35889155886192728568402790627569303552 := by
  decide +kernel

theorem candidate_improves : candidateVolume < baselineVolume := by
  rw [candidate_exact, baseline_exact]
  norm_num

#print axioms candidate_exact
#print axioms baseline_exact
#print axioms candidate_improves
end F01

