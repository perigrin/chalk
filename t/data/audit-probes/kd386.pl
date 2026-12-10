my %h = (k => 'cd'); my $x; my $r = ($x = $h{k}) =~ s/c/C/r; print "$r $x\n";
