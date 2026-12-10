my @a = ('ab'); for my $i (0 .. $#a) { my $e = $a[$i]; $e =~ s/a/A/; print "$e $a[$i]\n" }
