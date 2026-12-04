my $f = 1; my @d = (0) x 2 if $f; my @e = (1) x 2 if !$f; print scalar(@d), scalar(@e), "\n";
