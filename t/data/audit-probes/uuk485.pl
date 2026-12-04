my $x = "ab"; my $s = join ",", split(//, $x), do { $x = "zz"; "d" }; print "$s\n";
