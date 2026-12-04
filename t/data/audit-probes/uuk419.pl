my $x = "a"; my $s = join ",", ("q" =~ s/q/b/r), do { $x = 9; "d" }; print "$s\n";
