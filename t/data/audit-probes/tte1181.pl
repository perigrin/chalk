my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } sub r { return ($h{a}{b}, c()) } print join(",", map { $_ // "u" } r()), "\n";
