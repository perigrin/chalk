package K; use constant PI => 3; use constant { A => 1, B => 2 }; use constant L => (1, 2, 3); package main; print K::PI, K->PI, K::A + K::B, scalar(my @l = K::L), (K::L)[1], "\n";
