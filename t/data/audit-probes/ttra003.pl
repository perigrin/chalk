my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { if ($_[0]) { return (@$r, c()) } return } print join(",", r(1)), "\n";
