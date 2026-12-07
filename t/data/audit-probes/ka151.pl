my $x = $ENV{CHALK_NO_SUCH}; my @a = ($x // ()); my @b = (1, $x // (), 2); print scalar(@a), scalar(@b), "\n";
