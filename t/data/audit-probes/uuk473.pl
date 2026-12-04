my $x = "ab"; my $s = join ",", ($x =~ /(a)/), do { $x = "zz"; "d" }; print "$s\n";
