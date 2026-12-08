our $last; for my $e (5, 3, 8) { $last = $e if !defined $last || $e > $last } print "$last\n";
