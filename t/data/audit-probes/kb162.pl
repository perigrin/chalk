my %h = (k => 'xax'); my $t = $h{k}; $t =~ s/x/y/g; print "$h{k} $t\n";
