my $x = "a"; sub c { $x = "zzz"; "c" } my ($p, $q) = (length($x), c()); print $p // "u", "\n";
