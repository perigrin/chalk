my @a = ('ab', 'cd'); for my $e (@a, 'ef') { $e =~ tr/a-z/A-Z/ if $e ne 'ef'; print "@a " } print "@a\n";
