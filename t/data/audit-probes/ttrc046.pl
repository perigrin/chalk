my $x = "a"; sub c { $x = 9; "c" } my $s = ($x =~ s/z/b/gr) . c(); print "$s\n";
