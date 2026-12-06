our $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ($x =~ s/z/b/r, c()); print $p // "u", "\n";
