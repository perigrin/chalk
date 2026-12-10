my %h = (a => 'ab'); my @a = ('cd'); for my $e (@a, values %h) { $e =~ s/./X/; print "[$e]" } print "[@a $h{a}]\n";
