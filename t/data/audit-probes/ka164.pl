my $x = $ENV{CHALK_NO_SUCH} // 1; my @b = ($x && ()); my @c = (0 || $x && ()); print scalar(@b), scalar(@c), "\n";
