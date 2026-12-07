sub f { my %c; my @o; $c{$_}++ for @_; @o = sort keys %c; return "@o" } print f(qw(z y z)), "\n";
