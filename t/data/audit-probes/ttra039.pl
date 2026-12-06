my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = (@$r, c())[-1, 0]; print "@t\n";
