my $x = "a"; sub c { $x = 9; "c" } my $s = ($x =~ s/a/b/r =~ s/y/c/r) . c(); print "$s\n";
