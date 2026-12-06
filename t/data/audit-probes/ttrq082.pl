sub f { my $n = @_; my ($a, $b) = @_; my $l = $_[-1]; my $c = $#_; "$n$a$b$l$c" } print f(1, 2, 3), "\n";
