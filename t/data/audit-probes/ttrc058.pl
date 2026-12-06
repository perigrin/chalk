my $x = "a"; sub c { $x .= "q"; "c" } my $s = (($x =~ s/z/b/r)) . c(); print "$s\n";
