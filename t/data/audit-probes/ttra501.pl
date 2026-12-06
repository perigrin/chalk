my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { my $k = shift; return $k ? (@$r, c()) : () } print join(",", r(1)), "\n";
