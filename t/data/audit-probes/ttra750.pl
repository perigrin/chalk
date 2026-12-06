my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { return wantarray ? (sort { $a <=> $b } @x, c()) : 0 } print join(",", r()), "\n";
