my $x = $ENV{CHALK_NO_SUCH} // 1; my $s = sprintf '%d %d', $x, $x++; print "$s\n";
