my $x = "a"; sub c { $x = 9; "c" } my $s = (lc($x) =~ s/z/b/r) . c(); print "$s\n";
