my $x = 1; my $r = \$x; sub c { $x = 9; "c" } sub r { return ($$r, c()) } print join(",", map { $_ // "u" } r()), "\n";
