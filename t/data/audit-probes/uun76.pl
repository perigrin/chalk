my $x = { a => 1 }; my @l = map { $_ } scalar(keys %$x), do { $x->{b} = 9; "d" }; print "@l\n";
