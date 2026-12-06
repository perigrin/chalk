my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } my ($p, $q) = ($x =~ s/$w/b/r, c()); print $p // "u", "\n";
