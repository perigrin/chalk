my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
