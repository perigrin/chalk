my $x = "a"; sub c { $x = "z"; "c" } my ($p, $q) = (($x =~ /(a)/)[0], c()); print $p // "u", "\n";
