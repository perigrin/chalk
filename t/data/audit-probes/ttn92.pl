sub c1 { my $x = shift; return "t" if $x; my @n; (@n, @n) } my @a = c1(0); print scalar(@a), "\n";
