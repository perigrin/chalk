my $x = 1; sub c { $x = 9; "c" } sub r { return ($x, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
