my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } my ($p, $q) = ($cf->(), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
