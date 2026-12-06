my $x = "a\n"; sub c { $x = 9; "c" } my ($p, $q) = (chomp($x), c()); print $p // "u", "\n";
