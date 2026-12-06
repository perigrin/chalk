my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (@$r, (c() || 0)); print "@t\n";
