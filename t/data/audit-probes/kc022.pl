my $y = $ENV{CHALK_NO_SUCH} // 5; my $r = \$y; my $x; my $o = (($x = $y) += 2); print "$o $x $y\n";
