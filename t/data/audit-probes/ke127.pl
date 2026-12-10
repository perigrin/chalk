my @a = ('ab', 'cd'); for my $e (@a) { $e =~ tr/a-z/A-Z/ if $e =~ /a/; print "@a " } print "@a\n";
