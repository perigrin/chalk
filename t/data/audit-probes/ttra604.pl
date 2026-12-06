my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { return (map { @$_ } @x, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
