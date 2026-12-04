my %h = (a => 1); sub c { $h{a} = 9; "c" } my ($p, $q) = (@h{"a"}, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
