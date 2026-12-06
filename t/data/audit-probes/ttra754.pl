my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { return (sort { $a <=> $b } @x, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
