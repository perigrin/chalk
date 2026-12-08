my @a = (1); my @b = (2, 3); my $n = $ENV{CHALK_NO_SUCH} // 2; my @r = $n == 1 ? @a : $n == 2 ? @b : (); print scalar(@r), "\n";
