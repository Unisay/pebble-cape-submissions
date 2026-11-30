(program
  1.1.0
  [(lam a (lam b [(lam c (case (constr 0 c (con integer 1) (con integer 2)) c)) (lam c (lam d (lam e (case [[(builtin lessThanEqualsInteger) e] b] d (case (constr 0 c [[(builtin multiplyInteger) d] e] [a e]) c)))))])) [(builtin addInteger) (con integer 1)]]
)
