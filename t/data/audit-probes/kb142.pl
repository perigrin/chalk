my @a = (4, 5, 6); my $f = $ENV{CHALK_NO_SUCH} // 1; my $n = $f ? @a : 0; print "$n\n";
