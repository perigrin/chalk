my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = (1 ? (@$r, c()) : ()); print "@t\n";
