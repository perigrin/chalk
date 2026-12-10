my @a = (' ab ', ' cd'); for my $e (grep { /\S/ } @a) { $e =~ s/^\s+//; print "[$e]" } print "[@a]\n";
