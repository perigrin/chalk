my $x = "a"; sub c { $x .= "q"; "c" } my ($p, $q) = (($x =~ s/z/b/r), c()); print $p // "u", "\n";
