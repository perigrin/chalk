$_ = 1; my $s = join ",", map({ $_ } $_), do { $_ = 9; "d" }; print "$s\n";
