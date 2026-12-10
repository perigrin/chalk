my @a = ('ab', 'cd'); my @s; for my $e (@a) { push @s, sub { $e .= '!' } } $_->() for @s; print "[@a]\n";
