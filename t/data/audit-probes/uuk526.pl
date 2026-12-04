my $x = [1]; my @l = map { $_ // "u" } scalar(@$x), do { push @$x, 9; "d" }; print join(",", @l), "\n";
