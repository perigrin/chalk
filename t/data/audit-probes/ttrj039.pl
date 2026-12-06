my $x = "abc"; sub o :lvalue { substr($x, 1, 1) } o() = "Z"; print "$x\n";
