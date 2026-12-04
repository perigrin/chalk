my $x = "ab"; my $s = join ",", ($x =~ /(a)/)[0], do { $x = "zz"; "d" }; print "$s\n";
