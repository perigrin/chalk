our @Y = ('ab', 'cd'); for my $e (@Y) { for my $f ($e) { $f =~ s/^./X/; print "$Y[0]$Y[1] " } } print "@Y\n";
