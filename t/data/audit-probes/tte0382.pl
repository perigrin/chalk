my $r = [1, 2]; sub c { $r->[0] = 9; "c" } sub r { return ($r->[0], c()) } print join(",", map { $_ // "u" } r()), "\n";
