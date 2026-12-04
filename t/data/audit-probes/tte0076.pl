my $x = "ab"; sub c { chop($x); "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
