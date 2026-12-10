my %h = (k => 'ab'); (my $x = $h{k}) =~ s/a/A/ and print "$x "; print "$h{k}\n";
