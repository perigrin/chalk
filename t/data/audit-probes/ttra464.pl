my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t; push @t, @$r, c(); print "@t\n";
