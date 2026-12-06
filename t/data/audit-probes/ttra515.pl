my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (0); unshift @t, @$r, c(); print "@t\n";
