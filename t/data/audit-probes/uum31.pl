my @a = (1, 2); sub f { undef $_[0]; defined $_[0] ? "d" : "u" } print f(@a), defined $a[0] ? "d" : "u", "\n";
