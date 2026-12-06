my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return (@h{"a"}, c(), @h{"a"}) } print join(",", r()), "\n";
