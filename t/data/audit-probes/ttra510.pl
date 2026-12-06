my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return (c(), @$r) } print join(",", r()), "\n";
