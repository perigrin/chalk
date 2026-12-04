my $x = "a"; my $s = join ",", ($x =~ s/a/b/gr), do { $x = 9; "d" }; print "$s\n";
