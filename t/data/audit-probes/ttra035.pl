my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @t = grep { defined } (@$r, c()); print "@t\n";
