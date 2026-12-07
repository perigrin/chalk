my @n = (1, 2, 3, 4, 5); my $c = grep { $_ % 2 } @n; my $e = () = grep { !($_ % 2) } @n; print "$c $e\n";
