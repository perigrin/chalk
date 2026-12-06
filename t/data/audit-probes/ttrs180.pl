my %x = (k => 1); sub r { return (0, keys %x) } print join(",", r()), "\n";
