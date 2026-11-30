(program
  1.1.0
  (case (constr 0 [(builtin addInteger) (con integer -1)] [(builtin lessThanInteger) (con integer 0)]) (lam a (lam b [(lam c [c c]) (lam c (lam d (case [b d] (con integer 1) [[(builtin multiplyInteger) d] [[c c] [a d]]])))])))
)
