sub f { my $c = shift; my %h = (a => 1) if $c; scalar keys %h } print f(1), f(0), "\n";
