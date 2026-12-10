my @a = ('ab', 'cd'); sub up2 { $_[0] =~ s/./X/ } for my $e (@a) { up2($e); print "@a " } print "@a\n";
