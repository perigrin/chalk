my $x = $ENV{CHALK_NO_SUCH} // 0; my @a = ($x || ()); my @b = ($x && ()); my @c = ($x ? 1 : ()); print scalar(@a), scalar(@b), scalar(@c), "\n";
