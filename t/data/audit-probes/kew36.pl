my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/; undef $v; print "[", $v // 'u', "]" } print "[", $h{a} // 'u', "]\n";
