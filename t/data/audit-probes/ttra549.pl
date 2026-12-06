my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (@$r, map { c() } 1); print "@t\n";
