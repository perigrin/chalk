my $x = 1; sub c { $x = 9; "c" } sub r { my $k = shift; return $k ? ($x, c()) : () } print join(",", r(1)), "\n";
