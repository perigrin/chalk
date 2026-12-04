my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (reverse(@$r), c()) } print join(",", r()), "\n";
