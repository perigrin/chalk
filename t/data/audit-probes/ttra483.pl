my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = map { $_ } (@$r, c()); print "@t\n";
