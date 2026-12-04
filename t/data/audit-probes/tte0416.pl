my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } sub r { return ($r->@*, c()) } print join(",", map { $_ // "u" } r()), "\n";
