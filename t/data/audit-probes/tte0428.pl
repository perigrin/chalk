my $r = {a => 1}; sub c { $r->{a} = 9; "c" } my ($p, $q) = ($r->{a}, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
