my %h = (k => 'ab'); while (my ($k, $v) = each %h) { $v =~ s/a/A/; print "$v $h{k}\n" }
