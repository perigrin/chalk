my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } sub r { return ($x->(), c()) } print join(",", map { $_ // "u" } r()), "\n";
