my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { do { (@$r, c()) } } print join(",", r()), "\n";
