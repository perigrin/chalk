my @x = (1, 2); sub c { $x[1] = 9; "c" } my $f = sub { ($x[1], c()) }; print join(",", $f->()), "\n";
