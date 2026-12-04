my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } my ($p, $q) = ($r->@*, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
