my $x = 1; sub c { $x = 9; "c" } sub r { return (c(), $x) } print join(",", r()), "\n";
