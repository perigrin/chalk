sub r { my @a = (1, 2); return (@a, c(\@a)) } sub c { $_[0][1] = 9; "c" } print join(",", r()), "\n";
