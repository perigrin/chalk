my $x = "a1"; sub c { $x = "b2"; "c" } my ($p, $q) = (($x =~ /(\d)/), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
