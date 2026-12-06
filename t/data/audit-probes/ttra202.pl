my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { my $k = shift; return $k ? (@h{"a"}, c()) : () } print join(",", r(1)), "\n";
