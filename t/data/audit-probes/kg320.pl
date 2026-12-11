my %h = (a => 'ab', b => 'cd'); my @c; for my $e (@h{qw(a b)}) { push @c, sub { $e .= '!' } } $_->() for @c; print "[$h{a}$h{b}]\n";
