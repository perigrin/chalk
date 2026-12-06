my $x = 1; sub c { $x = 9; "c" } sub r { return wantarray ? ($x, c()) : 0 } print join(",", r()), "\n";
