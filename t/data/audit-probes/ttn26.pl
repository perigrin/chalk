sub r { my $r = shift; return (@$r, c($r)) } sub c { $_[0][1] = 9; "c" } print join(",", r([1, 2])), "\n";
