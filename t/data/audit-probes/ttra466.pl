my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (0); splice(@t, 1, 0, @$r, c()); print "@t\n";
