my $x; sub o :lvalue { $x } (o()) = (8, 9); print "$x\n";
