(program
  1.1.0
  (case (constr 0 [(builtin addInteger) (con integer -1)] [(builtin addInteger) (con integer -2)] [(builtin lessThanInteger) (con integer 1)]) (lam a (lam b (lam c [(lam d [d d]) (lam d (lam e (case [c e] e [[(builtin addInteger) [[d d] [b e]]] [[d d] [a e]]])))]))))
)
