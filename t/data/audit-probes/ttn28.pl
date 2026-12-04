sub r { my @a = (1, 2); my $r = \@a; return (@$r, c($r)) } sub c { $_[0][1] = 9; "c" } print join(",", r()), "\n";
