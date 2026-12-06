my $x = "a"; my $cp; sub c { $cp = 9; "c" } sub r { return (($cp = $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
