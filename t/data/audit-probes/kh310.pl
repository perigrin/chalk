sub each_arg { my $c = shift; $c->($_) for @_; return } my @a = ('a', 'b'); each_arg(sub { $_[0] .= '?' }, @a); print "[@a]\n";
