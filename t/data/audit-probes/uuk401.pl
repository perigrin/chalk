our $x = "a"; my $s = join ",", ($x =~ s/a/b/r), do { $x = 9; "d" }; print "$s\n";
