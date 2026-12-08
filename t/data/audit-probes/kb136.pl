my $f = $ENV{CHALK_NO_SUCH} // 1; my ($p, $q) = (1, 2); ($f ? $p : $q) = 5; print "$p $q\n";
