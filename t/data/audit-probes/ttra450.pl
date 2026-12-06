my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { return wantarray ? (@$r, c()) : 0 } print join(",", r()), "\n";
