my $f; { my $x = 5; $f = sub { $x += shift } } print $f->(1), $f->(1), "\n";
