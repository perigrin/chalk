sub each_arg { my $c = shift; $c->($_) for @_; return } my @a = ('a', 'b'); for my $i (1, 2) { each_arg(sub { $_[0] .= $i }, @a) } print "[@a]\n";
