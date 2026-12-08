my $y = $ENV{CHALK_NO_SUCH} // 6; my $r = \$y; my ($p, $q, $s, $t) = (0) x 4; ($p = $y) -= 1; ($q = $y) *= 2; ($s = $y) **= 2; ($t = $y) <<= 1; print "$p $q $s $t $y\n";
