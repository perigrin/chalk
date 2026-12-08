my $i = int($ENV{CHALK_NO_SUCH} // "42.9"); my $t = ($ENV{CHALK_NO_SUCH} // "0 but true") + 5; my $e = 1e21; print "$i $t $e\n";
