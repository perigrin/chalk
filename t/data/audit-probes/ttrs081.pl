my $h = {a => 1}; my @m = map { $_ *= 2 } %$h; print join(",", %$h), "\n";
