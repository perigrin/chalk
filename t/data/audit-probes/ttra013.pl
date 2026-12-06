my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my $f = sub { (@$r, c()) }; print join(",", $f->()), "\n";
