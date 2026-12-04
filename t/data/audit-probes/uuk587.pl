$_ = 1; my $s = join ",", $_, do { $_ = 9; "d" }; print "$s\n";
