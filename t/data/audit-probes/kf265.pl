my @a = ('ab', 'cd'); for my $r (\(@a)) { $$r .= '!' } print "[@a]\n";
