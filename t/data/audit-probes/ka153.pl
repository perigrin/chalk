sub f { return $_[0] // () } my @r = f(undef); my @s = f(5); print scalar(@r), scalar(@s), "\n";
