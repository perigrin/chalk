my $r = ['ab']; (my $x = ${$r}[0]) =~ s/a/A/; print "$x $r->[0]\n";
