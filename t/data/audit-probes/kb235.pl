my $y = $ENV{CHALK_NO_SUCH} // 2; my $r = \$y; my @o; for (1 .. 2) { (my $x = $y) += $_; push @o, $x } print "@o $y\n";
