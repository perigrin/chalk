my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } my ($p, $q) = ($x =~ s/$p/b/r, c()); print $p // "u", "\n";
