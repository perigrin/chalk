my $x = "a"; sub c { undef $x; "c" } my ($p, $q) = (defined($x), c()); print $p // "u", "\n";
