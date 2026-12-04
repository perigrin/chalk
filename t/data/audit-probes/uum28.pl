my @a = (3, 1, 2); sub f { my $m = shift; for (@_) { $m = $_ if $_ > $m } $m } print f(@a), scalar(@a), "\n";
