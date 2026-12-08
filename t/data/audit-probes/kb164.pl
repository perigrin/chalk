my %h = (k => 'abc'); (my $t = $h{k}) =~ tr/a-z/A-Z/; print "$h{k} $t\n";
