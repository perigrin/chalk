my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (@$r, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
