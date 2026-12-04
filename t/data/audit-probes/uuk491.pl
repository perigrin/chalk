my $x = "ab"; my $s = join ",", length($x), do { $x = "zzz"; "d" }; print "$s\n";
