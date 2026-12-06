my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (@$r, map { c() } 1); print "@t\n";
