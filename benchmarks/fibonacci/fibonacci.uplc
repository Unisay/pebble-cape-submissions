(program
  1.1.0
  (case (constr 0 [(builtin addInteger) (con integer 1)] [(builtin lessThanInteger) (con integer 1)]) (lam a (lam b (lam c (case [b c] c (case [(lam d (case (constr 0 d (con integer 1) (con integer 0) (con integer 2)) d)) (lam d (lam e (lam f (lam g (case [[(builtin lessThanEqualsInteger) g] c] (constr 0 e f) (case (constr 0 d [[(builtin addInteger) f] e] e [a g]) d))))))] (lam d (lam e d))))))))
)
