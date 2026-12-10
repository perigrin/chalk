my @a = ('ab', 'cd'); for my $e (@a) { my $r = \$e; $$r =~ tr/a-z/A-Z/; print "@a " } print "@a\n";
