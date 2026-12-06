my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } my $s = ($x =~ s/$w/b/r) . c(); print "$s\n";
