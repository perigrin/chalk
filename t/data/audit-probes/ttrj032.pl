my $x = 1; sub o :lvalue { $x } o()++; o() .= "a"; print "$x\n";
