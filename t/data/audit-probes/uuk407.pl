my $x = "a"; my $s = join ",", lc($x =~ s/a/B/r), do { $x = 9; "d" }; print "$s\n";
