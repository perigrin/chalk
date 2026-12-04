my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } my ($p, $q) = (delete $h{a}, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
