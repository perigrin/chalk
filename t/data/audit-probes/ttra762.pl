my @x = (2, 1); sub c { $x[1] = 9; "c" } my $f = sub { (sort { $a <=> $b } @x, c()) }; print join(",", $f->()), "\n";
