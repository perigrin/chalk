my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = (@$r, eval { c() }); print "@t\n";
