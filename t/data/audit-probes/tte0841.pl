my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } sub r { return ($cf->(), c()) } print join(",", map { $_ // "u" } r()), "\n";
