my %h = (k => 'abc'); my $r = \$h{k}; (my $x = $h{k}) =~ s/b/B/; (my $w = $h{k}) =~ tr/a-z/A-Z/; print "$h{k} $x $w\n";
