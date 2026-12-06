my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = (@$r, map { c() } 1); print "@t\n";
