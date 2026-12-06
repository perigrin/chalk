my %x = (k => 1); sub r { return (keys %x, 0) } print join(",", r()), "\n";
