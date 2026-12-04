my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } my ($p, $q) = ($h{a}{b}, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
