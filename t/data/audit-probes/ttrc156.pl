my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ($x =~ tr/z/b/r, c()); print $p // "u", "\n";
