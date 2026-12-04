my $x = "ab"; my $s = join ",", substr($x, 0, 1), do { $x = "zz"; "d" }; print "$s\n";
