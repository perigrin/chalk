my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my $f = sub { (map { @$_ } @x, c()) }; print join(",", $f->()), "\n";
