my $x; sub o :lvalue { $x } o() = 8; print "$x\n";
