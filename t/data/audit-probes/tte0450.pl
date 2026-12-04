my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } sub r { return ($d->{a}[0], c()) } print join(",", map { $_ // "u" } r()), "\n";
