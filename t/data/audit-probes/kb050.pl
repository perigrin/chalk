my $d = $ENV{CHALK_NO_SUCH} // 0; my $n = $ENV{CHALK_NO_SUCH} // 0; my $t = 1; for (1 .. $n) { $t = 10 / $d } print "ok $t\n";
