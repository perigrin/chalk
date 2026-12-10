my %h = (k => 'aab'); my $n = (my $x = $h{k}) =~ s/a/A/g; print "$n $x $h{k}\n";
