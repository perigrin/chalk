my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (1 ? (@$r, c()) : ()); print "@t\n";
