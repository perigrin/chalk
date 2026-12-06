my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return (@$r, c()) } sub w { return r() } print join(",", w()), "\n";
