my $x = $ENV{CHALK_NO_SUCH} // 7; my $y = $x / 2; my $z = int($x / 2); my $w = $x ** 0.5; printf "%s %s %.4f\n", $y, $z, $w;
