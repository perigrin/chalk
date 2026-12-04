my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { return (@$r, c()) } print join(",", r()), "\n";
