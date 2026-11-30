(program
  1.1.0
  (case
    (constr
      0
    [ (builtin addInteger) (con integer -1) ]
      [ (builtin lessThanInteger) (con integer 0) ]
    )
  (lam
      i_0
      (lam
        i_1
        [
          (lam i_2 [ i_2 i_2 ])
          (lam
            i_3
            (lam
              i_4
              (case
                [ i_1 i_4 ]
              (con integer 1)
                [
                  [ (builtin multiplyInteger) i_4 ] [ [ i_3 i_3 ] [ i_0 i_4 ] ]
                ]
              )
            )
          )
        ]
      )
    )
  )
)
