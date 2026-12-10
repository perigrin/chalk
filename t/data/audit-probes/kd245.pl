my %h = (k => 'ab'); if ((my $x = $h{k}) =~ s/a/A/) { print "$x " } print "$h{k}\n";
