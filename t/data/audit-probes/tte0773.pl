my $x = 1; my $z = 5; my $r = \$x; sub c { $r = \$z; "c" } sub r { return ($$r, c()) } print join(",", map { $_ // "u" } r()), "\n";
