my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return ((values %h), c()) } print join(",", map { $_ // "u" } r()), "\n";
