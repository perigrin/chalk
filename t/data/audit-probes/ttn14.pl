my $r = {a => 1}; sub c { $r->{a} = 9; "c" } sub r { return (@$r{"a"}, c()) } print join(",", r()), "\n";
