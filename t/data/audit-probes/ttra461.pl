my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { return (@$r, c(), @$r) } print join(",", r()), "\n";
