my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return wantarray ? (@$r, c()) : 0 } print join(",", r()), "\n";
