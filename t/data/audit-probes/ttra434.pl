my $x = 1; sub c { $x = 9; "c" } my @t = grep { defined } ($x, c()); print "@t\n";
