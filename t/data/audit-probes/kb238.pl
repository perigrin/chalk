my $y = $ENV{CHALK_NO_SUCH} // 2; my $r = \$y; my $x; ($x = $y) ||= 9; ($x = $y) //= 9; ($x = $y) &&= 9; print "$x $y\n";
