our @x = (1, 2); sub c { $x[1] = 9; "c" } my $f = sub { (@x, c()) }; print join(",", $f->()), "\n";
