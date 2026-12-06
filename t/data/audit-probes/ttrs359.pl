my %h = (k => "ab\n"); chomp(my $e = $h{k}); print "<$e>\n";
