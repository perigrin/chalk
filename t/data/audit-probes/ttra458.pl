my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { my @k = (1); for my $i (@k) { return (@$r, c()) } } print join(",", r()), "\n";
