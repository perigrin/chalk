my $x = $ENV{CHALK_NO_SUCH} // 9007199254740993; my $y = $x + 0.0; printf "%s %.0f %d\n", $x, $y, $x;
