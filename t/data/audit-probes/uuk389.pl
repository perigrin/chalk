my $x = "a"; my $s = join ",", ($x =~ s/a/b/r), do { my $q = 1; "d" }; print "$s\n";
