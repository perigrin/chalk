my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = (@$r, (1 ? c() : 0)); print "@t\n";
