my @x = (1, 2); sub c { $x[1] = 9; "c" } my $f = sub { (grep { 1 } @x, c()) }; print join(",", $f->()), "\n";
