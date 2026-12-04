my @x = (1, 2); my $i = 0; sub c { $x[0] = 9; "c" } sub r { return ($x[$i], c()) } print join(",", map { $_ // "u" } r()), "\n";
