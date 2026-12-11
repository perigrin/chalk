open my $fh, '<', \"abcdef" or die; my %h = (k => 'v'); read($fh, $h{k}, 3); print "[$h{k}]\n";
