my @a = ('ab', 'cd'); my @c; for my $e (@a) { push @c, sub { $e .= '!' } } $_->() for @c; print "[@a]\n";
