$_ = "a"; for my $i (1) { $_ .= "b" } map { $_ } 1; print "$_\n";
