my $x = 1; my $z; sub c { $x = 9; "c" } my ($p, $q) = (($z // $x), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
