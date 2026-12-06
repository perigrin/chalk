my $x = "a"; sub c { $x = "z"; "c" } my ($p, $q) = ($x =~ /(a)/, c()); print $p // "u", "\n";
