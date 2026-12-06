my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (grep { 1 } @x, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
