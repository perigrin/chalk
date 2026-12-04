my $x = "a"; my $s = join ",", map { $_ // "u" } ($x =~ tr/a/b/r), do { $x = 9; "d" }; print "$s\n";
