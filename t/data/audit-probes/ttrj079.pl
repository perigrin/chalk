my $t; $t = sub { my $x = shift; return "n" if $x > 5; $x ? $t->($x - 1) : () }; my @a = $t->(2); print scalar(@a), "\n";
