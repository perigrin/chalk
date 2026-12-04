my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return (@h{"a"}, c()) } print join(",", map { $_ // "u" } r()), "\n";
