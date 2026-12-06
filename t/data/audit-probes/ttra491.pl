my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (1 ? (@$r, c()) : ()); print "@t\n";
