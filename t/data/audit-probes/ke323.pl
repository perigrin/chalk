my $x = 'ab'; for my $e ($x . '') { $e =~ s/a/A/; print "$e $x\n" }
