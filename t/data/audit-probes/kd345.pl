my $x; my $rx = \$x; chop($x = $ENV{CHALK_NO_SUCH} // 'ab'); print "$$rx\n";
