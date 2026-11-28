import Mathlib.Logic.Function.Basic

theorem LeanGolf.cantor {α : Type u} (f : α → Set α) : ¬ Function.Surjective f := by intro h; obtain ⟨a,e⟩:=h {x|x∉f x}; have q : (a∈f a)=(a∉f a):=congrArg (a∈·) e; grind
