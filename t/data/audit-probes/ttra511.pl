my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return (@$r, c(), @$r) } print join(",", r()), "\n";
