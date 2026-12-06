my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { my $k = shift; return $k ? (@$r, c()) : () } print join(",", r(1)), "\n";
