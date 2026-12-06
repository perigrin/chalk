my $x = 1; sub c { $x = 9; "c" } sub r { if ($_[0]) { return ($x, c()) } return } print join(",", r(1)), "\n";
