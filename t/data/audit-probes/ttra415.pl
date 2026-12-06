my $x = 1; sub c { $x = 9; "c" } my @t = (0); unshift @t, $x, c(); print "@t\n";
