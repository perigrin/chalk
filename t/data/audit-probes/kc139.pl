my $x = $ENV{CHALK_NO_SUCH} // 1; my $s = $x . $x++; my $y = $ENV{CHALK_NO_SUCH} // 1; my $t = $y++ . $y; print "$s $t\n";
