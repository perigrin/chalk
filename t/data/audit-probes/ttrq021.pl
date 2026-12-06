our @l = (1, 2); my $n = "l"; { no strict "refs"; push @{$n}, 3; print "@{$n} ", scalar(@$n), "\n" }
