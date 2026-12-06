my $x = "a"; sub c { $x =~ /a/g; "c" } my ($p, $q) = (pos($x), c()); print $p // "u", "\n";
