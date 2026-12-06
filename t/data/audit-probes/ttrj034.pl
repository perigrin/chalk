my %x; sub o :lvalue { $x{$_[0]} } o("k") = 9; o("j") .= "a"; print join(",", map { "$_=$x{$_}" } sort keys %x), "\n";
