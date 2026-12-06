my %x = (k => 1); sub c { 0 } sub r { return (keys %x, c()) } print join(",", r()), "\n";
