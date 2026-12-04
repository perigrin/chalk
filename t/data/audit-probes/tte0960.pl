my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } sub r { return (delete $h{a}, c()) } print join(",", map { $_ // "u" } r()), "\n";
