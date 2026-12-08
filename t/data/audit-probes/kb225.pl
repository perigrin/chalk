my $y = $ENV{CHALK_NO_SUCH} // 5; my $r = \$y; my $x; ++($x = $y); print "$x $y\n";
