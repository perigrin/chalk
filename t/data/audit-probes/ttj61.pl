my @a = (1) ; my $aref = \@a; my @copy = ($aref) x 2; push @{$copy[0]}, 2; my @indep = map { [@a] } 1..2; push @{$indep[0]}, 3; print scalar(@{$copy[1]}), scalar(@{$indep[1]}), scalar(@a), "\n";
