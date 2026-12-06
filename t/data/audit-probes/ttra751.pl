my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { my $k = shift; return $k ? (sort { $a <=> $b } @x, c()) : () } print join(",", r(1)), "\n";
