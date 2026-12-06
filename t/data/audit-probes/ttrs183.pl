my %x = (k => 1); sub c { $x{j} = 2; 0 } sub r { return (sort(keys %x), c()) } print join(",", r()), "\n";
