my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return (@h{"a"}, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
