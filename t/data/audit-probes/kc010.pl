my $z = $ENV{CHALK_NO_SUCH} // 5; my $r = \$z; my ($x, $y); ($x = $y = $z) += 1; print "$x $y $z\n";
