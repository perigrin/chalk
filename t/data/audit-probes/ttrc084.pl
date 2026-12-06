my @x = ("a"); sub c { $x[0] = 9; "c" } my ($p, $q) = ($x[0] =~ s/z/b/r, c()); print $p // "u", "\n";
