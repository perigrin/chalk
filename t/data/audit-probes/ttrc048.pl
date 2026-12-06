my $x = "a"; sub c { $x = 9; "c" } my ($p, $q) = ($x =~ s/z/b/gr, c()); print $p // "u", "\n";
