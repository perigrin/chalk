my $y = $ENV{CHALK_NO_SUCH} // 2; my $r = \$y; my $x; ($x = $y) += 5; print "$x $y\n";
