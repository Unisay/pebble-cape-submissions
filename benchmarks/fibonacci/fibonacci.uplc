(program
  1.1.0
  (case (constr 0 [(builtin addInteger) (con integer 1)] [(builtin lessThanInteger) (con integer 1)]) (lam a (lam b (lam c (case [b c] c (case [(lam d [(lam e [(lam f (case (constr 0 f (con integer 1) (con integer 0) (con integer 2)) f)) (lam f (lam g (lam h (lam i (case [[e i] c] (constr 0 g h) (case (constr 0 f [[d h] g] g [a i]) f))))))]) (builtin lessThanEqualsInteger)]) (builtin addInteger)] (lam d (lam e d))))))))
)
