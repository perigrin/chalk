my $y = $ENV{CHALK_NO_SUCH} // 6; my $r = \$y; my ($a, $b) = (0, 0); ($a = $y) &= 3; ($b = $y) ^= 5; print "$a $b $y\n";
