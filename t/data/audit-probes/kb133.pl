my $u = $ENV{CHALK_NO_SUCH}; my @a = ($u ? (1, 2) : (3)); my @b = (!$u ? (1, 2) : (3)); print scalar(@a), scalar(@b), "\n";
