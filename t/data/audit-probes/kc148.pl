my $x = $ENV{CHALK_NO_SUCH} // 2; my $s = sprintf '%s', ($x *= 3) . $x; printf "%s %s\n", $s, $x;
