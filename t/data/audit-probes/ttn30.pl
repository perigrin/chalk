sub r { my %h = (a => 1); return (%h, c(\%h)) } sub c { $_[0]{a} = 9; "c" } print join(",", r()), "\n";
