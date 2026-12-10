my @a = ('ab', 'cd'); my %h = (a => 'ef'); for my $e (@a, $h{a}) { $e =~ s/./X/ } print "[@a $h{a}]\n";
