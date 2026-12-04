my $x = "a"; my $w = 0; my $s = join ",", ($x =~ s/a/b/r), do { $w = 9; "d" }; print "$s\n";
