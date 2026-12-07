my $x = $ENV{CHALK_NO_SUCH}; my @e; my @b = ($x // @e); my @c = ($x || @e, 1); print scalar(@b), scalar(@c), "\n";
