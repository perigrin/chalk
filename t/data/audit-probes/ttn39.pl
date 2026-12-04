my $r = \my @a; @a = (1, 2); sub c { $a[1] = 9; "c" } sub r { return (@$r, c()) } print join(",", r()), "\n";
