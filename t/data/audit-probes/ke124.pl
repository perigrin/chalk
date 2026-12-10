my @a = ('ab', 'cd'); for my $e (@a) { $e =~ s/a/A/; $e =~ s/b/B/; print "@a " } print "@a\n";
