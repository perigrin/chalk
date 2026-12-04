my $x = 1; my $r = \$x; sub c { $$r++; "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
