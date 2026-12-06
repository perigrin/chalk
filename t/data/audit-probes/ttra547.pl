my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (@$r, (1 ? c() : 0)); print "@t\n";
