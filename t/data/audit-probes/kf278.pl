my %h = (a => 'ab'); my @s; for my $e (values %h) { push @s, sub { $e .= '!' } } $_->() for @s; print "[$h{a}]\n";
