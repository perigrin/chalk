my $x = "a"; my $s = join ",", map { $_ // "u" } substr($x, 0), do { $x = "zz"; "d" }; print "$s\n";
