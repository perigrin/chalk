my @a = ('ab', 'cd'); my @b = ('ef'); for my $e (@a, @b) { $e =~ s/./X/ unless $e eq 'ef' } print "[@a @b]\n";
