my $f = sub { my $x = shift; return "t" if $x; () }; my @a = ($f->(0), $f->(1)); print scalar(@a), "\n";
