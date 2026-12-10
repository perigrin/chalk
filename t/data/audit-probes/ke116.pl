my @a = ("ab\n", "cd\n"); for my $e (@a) { my $c = chomp $e; print "$c:", join(',', @a), ' ' } print join(',', @a), "\n";
