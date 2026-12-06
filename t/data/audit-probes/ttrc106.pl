our $x = "a"; sub c { $x = 9; "c" } my $s = ($x =~ s/z/b/r) . c(); print "$s\n";
