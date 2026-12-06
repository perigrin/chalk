my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ($x =~ s/a/b/r =~ s/y/c/r, c()); print $p // "u", "\n";
