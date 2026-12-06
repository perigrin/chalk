my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } sub r { return ($$rx =~ s/z/b/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
