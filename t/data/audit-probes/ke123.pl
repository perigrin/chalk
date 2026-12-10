my @a = ('ab', 'cd'); for my $e (@a) { $e =~ s/a/A/ or $e =~ s/c/C/; print "@a " } print "@a\n";
