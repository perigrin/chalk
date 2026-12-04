my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
