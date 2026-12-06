my @x = (1, 2); sub c { $x[1] = 9; "c" } my $f = sub { (reverse @x, c()) }; print join(",", $f->()), "\n";
