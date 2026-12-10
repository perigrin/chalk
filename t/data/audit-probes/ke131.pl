my @a = ('ab', 'cd'); sub up { $_[0] =~ tr/a-z/A-Z/ } for my $e (@a) { up($e); print "@a " } print "@a\n";
