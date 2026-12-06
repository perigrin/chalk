my $x = 5; sub o :lvalue { $x } my $y = o(); $y = 1; print "$x\n";
