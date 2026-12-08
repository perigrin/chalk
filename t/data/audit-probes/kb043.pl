my $s = $ENV{CHALK_NO_SUCH} // "abcabc"; my $i = index($s, 'c'); my $j = rindex($s, 'c'); my $k = index($s, 'c', $i + 1); print "$i $j $k\n";
