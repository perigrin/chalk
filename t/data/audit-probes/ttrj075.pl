sub t { my $x = shift; return "n" if $x > 2; $x ? t($x - 1) : () } my @a = t(2); my @b = t(3); print scalar(@a), scalar(@b), "\n";
