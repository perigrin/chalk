my $y = $ENV{CHALK_NO_SUCH} // 'a'; my $r = \$y; my @o; for my $i (1 .. 3) { (my $x = $y) x= $i; push @o, $x } print "@o $y\n";
