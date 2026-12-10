my $x; my $rx = \$x; my %h = (k => 'ab'); ($x = $h{k}) =~ s/a/A/; print "$$rx $h{k}\n";
