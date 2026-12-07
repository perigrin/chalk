my @n = qw(a b c); print( (grep { $_ eq 'b' } @n) ? "has\n" : "no\n"); print( (grep { $_ eq 'z' } @n) ? "has\n" : "no\n");
