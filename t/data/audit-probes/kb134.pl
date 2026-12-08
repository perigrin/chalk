my $f = $ENV{CHALK_NO_SUCH} // 1; my ($c, $d) = (0, 0); $f && ($c = 1); $f || ($d = 2); print "$c $d\n";
