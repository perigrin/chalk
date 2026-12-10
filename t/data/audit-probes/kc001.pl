my $y = $ENV{CHALK_NO_SUCH} // 6; my $r = \$y; my ($a, $b, $c, $d) = (0) x 4; ($a = $y) /= 2; ($b = $y) %= 4; ($c = $y) >>= 1; ($d = $y) |= 1; print "$a $b $c $d $y\n";
