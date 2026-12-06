my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } my $s = ($x =~ s/$p/b/r) . c(); print "$s\n";
