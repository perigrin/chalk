my $x = "a"; sub c { $x = 9; "c" } my $s = ($x =~ tr/z/b/r) . c(); print "$s\n";
