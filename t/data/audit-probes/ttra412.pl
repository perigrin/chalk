my $x = 1; sub c { $x = 9; "c" } my $f = sub { ($x, c()) }; print join(",", $f->()), "\n";
