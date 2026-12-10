my %h = (a => 'abab'); for my $e (values %h) { pos($e) = 2; $e =~ /\G(.)/g; print "[$1]" } print "[", pos($h{a}) // 'u', "]\n";
