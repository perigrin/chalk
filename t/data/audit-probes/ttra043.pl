my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = (@$r, scalar(c())); print "@t\n";
