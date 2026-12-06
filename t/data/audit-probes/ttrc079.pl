my @x = ("a"); sub c { $x[0] = 9; "c" } sub r { return ($x[0] =~ s/z/b/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
