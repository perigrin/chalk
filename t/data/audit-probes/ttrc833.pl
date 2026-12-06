my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } sub r { return ($$w, c()) } print join(",", map { $_ // "u" } r()), "\n";
