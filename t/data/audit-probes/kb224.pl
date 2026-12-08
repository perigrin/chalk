my $y = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$y; my $x; ($x = $y) x= 3; print "$x $y\n";
